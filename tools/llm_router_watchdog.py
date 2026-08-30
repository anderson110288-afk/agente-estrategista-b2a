#!/usr/bin/env python3
"""Hermes LLM router watchdog.

Objetivo:
- Preferir modelos free sempre que houver disponibilidade.
- Detectar modelos free do OpenRouter.
- Manter GPT / OpenAI Codex como última opção.
- Reordenar fallback_providers quando houver mudanças de saldo/quota.
- Opcionalmente vigiar logs e disparar uma nova avaliação.

O script não substitui o failover nativo do Hermes; ele mantém a ordem
configurada sempre pronta para o roteamento automático do Hermes.

Uso:
  python llm_router_watchdog.py --once --dry-run
  python llm_router_watchdog.py --once
  python llm_router_watchdog.py --interval 600 --watch-log /opt/data/logs/dashboard.log

Se stdout ficar vazio, o cronjob fica silencioso.
"""

from __future__ import annotations

import argparse
import os
import re
import sys
import time
from dataclasses import dataclass
from decimal import Decimal, InvalidOperation
from pathlib import Path
from typing import Any, Iterable, Optional

try:
    import yaml
except ModuleNotFoundError:
    yaml = None  # optional dependency

REPO_ROOT = Path(__file__).resolve().parent
if str(REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(REPO_ROOT))
os.environ.setdefault("HERMES_HOME", str(Path.home() / ".hermes"))

from agent.model_metadata import fetch_model_metadata  # noqa: E402
from hermes_cli.config import load_config, save_config  # noqa: E402
from hermes_cli.auth import get_provider_auth_state  # noqa: E402
from hermes_cli.models import (  # noqa: E402
    check_nous_free_tier,
    get_curated_nous_model_ids,
    get_pricing_for_provider,
    partition_nous_models_by_tier,
    pick_silent_default_model,
    union_with_portal_free_recommendations,
    union_with_portal_paid_recommendations,
)

DEFAULT_WATCH_PATTERNS = (
    "HTTP 402",
    "HTTP 429",
    "insufficient balance",
    "insufficient credits",
    "exceeded_current_quota_error",
    "quota",
    "rate limit",
    "billing",
)

DEFAULT_OPENROUTER_LIMIT = 6
DEFAULT_NOUS_LIMIT = 3


@dataclass(frozen=True)
class RouteEntry:
    provider: str
    model: str
    base_url: str = ""
    api_mode: str = ""
    source: str = ""
    score: tuple[int, int, str] = (0, 0, "")

    def to_config(self) -> dict[str, str]:
        entry = {"provider": self.provider, "model": self.model}
        if self.base_url:
            entry["base_url"] = self.base_url
        if self.api_mode:
            entry["api_mode"] = self.api_mode
        return entry


def _load_spec(path: Optional[Path]) -> dict[str, Any]:
    if not path or not path.exists() or yaml is None:
        return {}
    with path.open("r", encoding="utf-8") as fh:
        data = yaml.safe_load(fh) or {}
    return data if isinstance(data, dict) else {}


def _spec_router_cfg(spec: dict[str, Any]) -> dict[str, Any]:
    cfg = spec.get("llm_router", {})
    return cfg if isinstance(cfg, dict) else {}


def _is_zero_price(value: Any) -> bool:
    if value in {None, ""}:
        return False
    try:
        return Decimal(str(value)).is_zero()
    except (InvalidOperation, ValueError, TypeError):
        return False


def _pricing_is_free(pricing: Any) -> bool:
    if not isinstance(pricing, dict):
        return False
    return _is_zero_price(pricing.get("prompt")) and _is_zero_price(pricing.get("completion")) and (
        pricing.get("request") in {None, "", 0, 0.0, "0", "0.0"} or _is_zero_price(pricing.get("request"))
    )


def _score_entry(*, free: bool, context_length: int = 0, model: str = "") -> tuple[int, int, str]:
    return (1 if free else 0, context_length, model.lower())


def _normalize_route(provider: str, model: str, base_url: str = "", api_mode: str = "") -> RouteEntry:
    return RouteEntry(
        provider=(provider or "").strip().lower(),
        model=(model or "").strip(),
        base_url=(base_url or "").strip(),
        api_mode=(api_mode or "").strip(),
    )


def _dedupe_routes(routes: Iterable[RouteEntry]) -> list[RouteEntry]:
    out: list[RouteEntry] = []
    seen: set[tuple[str, str, str, str]] = set()
    for route in routes:
        key = (route.provider.lower(), route.model.lower(), route.base_url.rstrip("/"), route.api_mode.lower())
        if key in seen:
            continue
        seen.add(key)
        out.append(route)
    return out


def _manual_routes(spec: dict[str, Any]) -> list[RouteEntry]:
    routes: list[RouteEntry] = []
    for item in spec.get("manual_fallbacks", []) or []:
        if not isinstance(item, dict):
            continue
        provider = str(item.get("provider", "") or "").strip()
        model = str(item.get("model", "") or "").strip()
        if not provider or not model:
            continue
        routes.append(
            _normalize_route(
                provider,
                model,
                base_url=str(item.get("base_url", "") or ""),
                api_mode=str(item.get("api_mode", "") or ""),
            )
        )
    return routes


def _current_primary() -> Optional[RouteEntry]:
    cfg = load_config()
    model_cfg = cfg.get("model") if isinstance(cfg, dict) else None
    if not isinstance(model_cfg, dict):
        return None
    provider = str(model_cfg.get("provider", "") or "").strip()
    model = str(model_cfg.get("default", model_cfg.get("model", "")) or "").strip()
    if not provider or not model:
        return None
    return _normalize_route(
        provider,
        model,
        base_url=str(model_cfg.get("base_url", "") or ""),
        api_mode=str(model_cfg.get("api_mode", "") or ""),
    )


def _openrouter_free_routes(limit: int) -> list[RouteEntry]:
    try:
        metadata = fetch_model_metadata(force_refresh=True)
    except Exception:
        return []

    best: list[RouteEntry] = []
    seen_entries: set[int] = set()
    for model_id, info in metadata.items():
        if not isinstance(info, dict):
            continue
        if id(info) in seen_entries:
            continue
        seen_entries.add(id(info))
        pricing = info.get("pricing") or {}
        if not _pricing_is_free(pricing):
            continue
        try:
            context_length = int(info.get("context_length") or 0)
        except (TypeError, ValueError):
            context_length = 0
        best.append(
            RouteEntry(
                provider="openrouter",
                model=model_id,
                source="openrouter-free",
                score=_score_entry(free=True, context_length=context_length, model=model_id),
            )
        )

    best.sort(key=lambda r: r.score, reverse=True)
    return best[: max(0, limit)]


def _nous_routes(limit: int) -> list[RouteEntry]:
    try:
        free_tier = check_nous_free_tier(force_fresh=True)
    except Exception:
        free_tier = False

    try:
        model_ids = get_curated_nous_model_ids()
        pricing = get_pricing_for_provider("nous") or {}
    except Exception:
        return []

    portal_url = ""
    try:
        state = get_provider_auth_state("nous") or {}
        portal_url = str(state.get("portal_base_url", "") or "")
    except Exception:
        portal_url = ""

    try:
        if free_tier:
            model_ids, pricing = union_with_portal_free_recommendations(model_ids, pricing, portal_url)
            model_ids, _unavailable = partition_nous_models_by_tier(model_ids, pricing, free_tier=True)
        else:
            model_ids, pricing = union_with_portal_paid_recommendations(model_ids, pricing, portal_url)
    except Exception:
        pass

    if not model_ids:
        return []

    try:
        selected = pick_silent_default_model(model_ids, provider="nous")
    except Exception:
        selected = model_ids[0]

    routes: list[RouteEntry] = []
    if selected:
        routes.append(_normalize_route("nous", selected))

    for mid in model_ids:
        if mid == selected:
            continue
        routes.append(_normalize_route("nous", mid))
        if len(routes) >= limit:
            break
    return routes[: max(0, limit)]


def _last_resort_route(current: Optional[RouteEntry]) -> Optional[RouteEntry]:
    if current and current.provider in {"openai-codex", "openai", "openai-api"}:
        return _normalize_route(current.provider, current.model, current.base_url, current.api_mode)
    if current and current.model.lower().startswith("gpt"):
        return current
    return _normalize_route("openai-codex", "gpt-5.4-mini")


def build_route_plan(spec: dict[str, Any]) -> tuple[Optional[RouteEntry], list[RouteEntry], dict[str, Any]]:
    router_cfg = _spec_router_cfg(spec)
    openrouter_limit = int(router_cfg.get("openrouter_limit", DEFAULT_OPENROUTER_LIMIT) or DEFAULT_OPENROUTER_LIMIT)
    nous_limit = int(router_cfg.get("nous_limit", DEFAULT_NOUS_LIMIT) or DEFAULT_NOUS_LIMIT)
    promote_free_primary = bool(router_cfg.get("promote_free_primary", True))

    current = _current_primary()
    manual = _manual_routes(spec)
    openrouter_routes = _openrouter_free_routes(openrouter_limit)
    nous_routes = _nous_routes(nous_limit)
    last_resort = _last_resort_route(current)

    ordered = _dedupe_routes([
        *openrouter_routes,
        *nous_routes,
        *manual,
    ])

    if last_resort is not None:
        ordered = [
            route
            for route in ordered
            if (route.provider, route.model, route.base_url, route.api_mode)
            != (last_resort.provider, last_resort.model, last_resort.base_url, last_resort.api_mode)
        ]
        ordered.append(last_resort)

    primary: Optional[RouteEntry] = current
    if promote_free_primary:
        if openrouter_routes:
            primary = openrouter_routes[0]
        elif nous_routes:
            primary = nous_routes[0]
        elif current is None and ordered:
            primary = ordered[0]

    if primary is not None:
        ordered = [
            r for r in ordered
            if (r.provider, r.model, r.base_url, r.api_mode)
            != (primary.provider, primary.model, primary.base_url, primary.api_mode)
        ]

    details = {
        "current": current.to_config() if current else None,
        "openrouter_free": [r.to_config() for r in openrouter_routes],
        "nous_candidates": [r.to_config() for r in nous_routes],
        "manual": [r.to_config() for r in manual],
        "last_resort": last_resort.to_config() if last_resort else None,
    }
    return primary, ordered, details


def apply_route_plan(primary: Optional[RouteEntry], fallback_chain: list[RouteEntry], *, dry_run: bool = False) -> bool:
    cfg = load_config()
    before_model = cfg.get("model")
    before_fallbacks = cfg.get("fallback_providers")

    if primary is not None:
        cfg["model"] = {"provider": primary.provider, "default": primary.model}
        if primary.base_url:
            cfg["model"]["base_url"] = primary.base_url
        if primary.api_mode:
            cfg["model"]["api_mode"] = primary.api_mode

    cfg["fallback_providers"] = [route.to_config() for route in fallback_chain]

    changed = cfg.get("model") != before_model or cfg.get("fallback_providers") != before_fallbacks
    if not changed:
        return False
    if dry_run:
        return True

    save_config(cfg)
    return True


def _watch_log(path: Path, patterns: list[str]) -> Iterable[str]:
    if not path.exists():
        return iter(())
    compiled = [re.compile(p, re.IGNORECASE) for p in patterns]

    def _gen() -> Iterable[str]:
        with path.open("r", encoding="utf-8", errors="replace") as fh:
            fh.seek(0, os.SEEK_END)
            while True:
                line = fh.readline()
                if not line:
                    time.sleep(1.0)
                    continue
                if any(rx.search(line) for rx in compiled):
                    yield line.rstrip("\n")

    return _gen()


def _print_plan(primary: Optional[RouteEntry], fallback_chain: list[RouteEntry], details: dict[str, Any], *, changed: bool, dry_run: bool) -> None:
    print("\n=== Hermes LLM router watchdog ===")
    print(f"Changed:   {'yes' if changed else 'no'}")
    print(f"Dry run:   {'yes' if dry_run else 'no'}")
    if primary:
        print(f"Primary:   {primary.provider}/{primary.model}")
    else:
        print("Primary:   <unchanged / not found>")
    print(f"Fallbacks: {len(fallback_chain)}")
    for i, route in enumerate(fallback_chain, 1):
        suffix = f" [{route.base_url}]" if route.base_url else ""
        print(f"  {i:02d}. {route.provider}/{route.model}{suffix}")
    if details.get("openrouter_free"):
        print("\nOpenRouter free models detectados:")
        for route in details["openrouter_free"]:
            print(f"  - {route['provider']}/{route['model']}")
    if details.get("nous_candidates"):
        print("\nNous candidates:")
        for route in details["nous_candidates"]:
            print(f"  - {route['provider']}/{route['model']}")
    if details.get("last_resort"):
        lr = details["last_resort"]
        print(f"\nLast resort: {lr['provider']}/{lr['model']}")
    print()


def refresh_once(spec: dict[str, Any], *, dry_run: bool = False, verbose: bool = False) -> bool:
    primary, fallback_chain, details = build_route_plan(spec)
    changed = apply_route_plan(primary, fallback_chain, dry_run=dry_run)
    if verbose or dry_run or changed:
        _print_plan(primary, fallback_chain, details, changed=changed, dry_run=dry_run)
    return changed


def main() -> int:
    parser = argparse.ArgumentParser(description="Mantém o roteamento Hermes priorizando modelos free e deixando GPT por último.")
    parser.add_argument("--config", type=Path, default=None, help="YAML opcional com overrides/manual_fallbacks.")
    parser.add_argument("--once", action="store_true", help="Executa uma única vez e sai.")
    parser.add_argument("--dry-run", action="store_true", help="Mostra o plano sem gravar config.yaml.")
    parser.add_argument("--interval", type=int, default=0, help="Executa em loop a cada N segundos.")
    parser.add_argument("--watch-pattern", action="append", default=None, help="Regex extra para gatilhos de re-rotação.")
    parser.add_argument("--verbose", action="store_true", help="Mostra o plano completo mesmo sem mudança.")
    parser.add_argument("--watch-log", type=Path, default=None, help="Arquivo de log para vigiar erros de quota/limite.")
    args = parser.parse_args()

    spec = _load_spec(args.config)
    router_cfg = _spec_router_cfg(spec)
    patterns = list(DEFAULT_WATCH_PATTERNS)
    patterns.extend(str(p) for p in router_cfg.get("watch_patterns", []) or [] if str(p).strip())
    if args.watch_pattern:
        patterns.extend(args.watch_pattern)

    if args.once or args.interval <= 0:
        refresh_once(spec, dry_run=args.dry_run, verbose=args.verbose)
        return 0

    log_iter = iter(())
    if args.watch_log is not None:
        log_iter = _watch_log(args.watch_log, patterns)

    last_refresh = 0.0
    while True:
        now = time.monotonic()
        if now - last_refresh >= args.interval:
            refresh_once(spec, dry_run=args.dry_run, verbose=args.verbose)
            last_refresh = now

        if args.watch_log is not None:
            try:
                line = next(log_iter)
            except StopIteration:
                time.sleep(1.0)
                continue
            print(f"\n[quota-trigger] {line}")
            refresh_once(spec, dry_run=args.dry_run, verbose=True)
            last_refresh = time.monotonic()
        else:
            time.sleep(1.0)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
