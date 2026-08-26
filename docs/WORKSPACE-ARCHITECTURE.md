# B2A Marketing — Workspace Architecture

## Canonical project root

The immutable project root is `C:\Users\USER\Documents\MARKETING`. Its single machine-readable definition is `config/workspace.json`. `CWD` is treated as unrelated until explicitly validated.

## Job lifecycle

```text
USER INPUT
  -> CREATE JOB
  -> WORKSPACE PREFLIGHT
  -> INGEST INPUT
  -> MARKETING
  -> EDITOR
  -> ART DIRECTOR
  -> PRODUCER
  -> TECHNICAL QA
  -> VISUAL QA
  -> WORKSPACE POSTFLIGHT
  -> HUMAN REVIEW
```

For `PLAN_ONLY`, the lifecycle ends after Marketing with `PLAN_READY`. For `PRODUCE`, Marketing may end the job with `DO_NOT_PRIORITIZE`; otherwise it emits `MARKETING-DEMAND.md` and the existing production stages continue.

## One-command entrypoint

`tools/invoke-b2a-content.ps1` is the only entrypoint. It routes `PRODUCE` and `PLAN_ONLY`, generates a readable job ID, ingests available media/context, runs preflight and calls the existing orchestrator. Production sequences Marketing, Editor, Art Director, Producer, HTML/CSS/Playwright rendering, Technical QA, Visual QA, postflight and human review. Planning requires no media and ends after Marketing. `tools/run-content-pipeline.ps1` is compatibility-only and is not referenced by the active runtime.

Control commands (`APROVADO`, `REFAZER`, `REJEITADO`, `CONTINUAR`) use the same entrypoint and persisted `STATE.json`.

`tools/create-job.ps1` creates and persists all canonical paths. Agents receive validated paths and do not invent job folders.

## Paths and contracts

- Job state and reports: `runs/[JOB-ID]/`
- Job work/temp: `runs/[JOB-ID]/work/`
- QA: `runs/[JOB-ID]/qa/`
- External input ingestion: `input/[JOB-ID]/`
- Canonical B2A context: `input/B2A/`
- Marketing output: `agents/b2a-content-marketing/outputs/[JOB-ID]/`
- Editor output: `agents/b2a-content-editor/outputs/[JOB-ID]/`
- Art Director output: `agents/b2a-art-director/outputs/[JOB-ID]/`
- Producer output: `agents/b2a-content-producer/outputs/[JOB-ID]/`
- Final artifacts: `agents/b2a-content-producer/outputs/[JOB-ID]/final/`
- Approved templates: `agents/b2a-content-producer/templates/`
- Experimental capabilities: `agents/b2a-content-producer/capabilities/experimental/`

For social content, HTML/CSS is editable production source and rendering infrastructure. The final artifact remains PNG, JPG or MP4 according to the Editor's format decision.

## Responsibility and context handoff

`HUMAN OWNER → MARKETING → EDITOR → ART DIRECTOR → PRODUCER → QA → HUMAN REVIEW`.

Marketing owns strategic necessity and priority. Editor owns communication and final editorial format. Art Director owns visual expression. Producer owns technical implementation. Each layer returns impossibility or missing evidence to the previous specialist and never silently rewrites another layer's decision.

`input/B2A/CONTEXT-INDEX.md` is the canonical source map. Context is loaded selectively and compressed through `MARKETING-DEMAND.md`, `EDITORIAL-PACKAGE.md` and `ART-DIRECTION.md`.

## External inputs

Explicit user-provided paths may be read as authorized inputs. They do not redefine the project root. `create-job.ps1` copies external files into the job input root and records original path, internal path, SHA-256, media type and ingestion timestamp in `INPUT-MANIFEST.json`.

## Workspace guard

`tools/workspace-guard.psm1` normalizes absolute and relative paths, resolves existing reparse points where available and applies Windows case-insensitive boundary checks. Relative paths resolve against the configured project root, never against `process.cwd()`.

External authorized reads and copy sources are allowed. Writes, copy/move destinations, outputs and temp directories outside the canonical root are blocked with explicit failure states:

- `BLOCKED_BY_WORKSPACE`
- `STATE_INVALID_WORKSPACE`
- `JOB_WORKSPACE_VIOLATION`
- `BLOCK_WRITE_OUTSIDE_PROJECT_ROOT`

## Preflight, postflight and manifests

Preflight validates persisted job paths before the Editor. Postflight validates `FILESYSTEM-MANIFEST.json` and any observed paths after production/QA. A successful postflight requires `EXTERNAL_WRITES = 0`.

The filesystem manifest records relevant artifacts rather than every disposable filesystem operation.

## Capability registry

Capabilities not formally approved remain under `capabilities/experimental/`. They are not templates and are never selected automatically for social content.
