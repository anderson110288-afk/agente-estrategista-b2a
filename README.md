# B2A Marketing

Pipeline oficial automatizado de produção: Workspace Preflight → ingestão → Marketing → Editor → Diretor de Arte → Produtor → HTML/CSS/Playwright → Technical QA → Visual QA → Workspace Postflight → Human Review.

## Uso normal

1. Anexe fotos ou vídeos.
2. Escreva: **“Produza conteúdo com estas imagens.”**
3. Opcionalmente, acrescente `Contexto: ...`.
4. Aguarde as peças finais.
5. Responda: **APROVADO**, **REFAZER** ou **REJEITADO**.

Marketing decide se existe necessidade/oportunidade e entrega `MARKETING-DEMAND.md`. O Editor transforma a demanda em comunicação e decide o formato editorial final. Se Marketing retornar `DO_NOT_PRIORITIZE`, o pipeline para antes do Editor.

## Planejamento sem produção

Use, por exemplo: **“Planeje os conteúdos desta semana.”** Não é necessária mídia. O entrypoint executa somente Marketing, produz `MARKETING-PLAN.md` e termina em `PLAN_READY`; Editor, Art Director e Producer não são executados.

O único entrypoint é `tools/invoke-b2a-content.ps1`. `PRODUCE` termina em `DRAFT_READY_FOR_HUMAN_REVIEW`; `PLAN_ONLY` termina em `PLAN_READY`. Bannerbear, System.Drawing e wrappers anteriores permanecem apenas como histórico/compatibilidade, fora do runtime principal.

Arquitetura e isolamento: `PROJECT_ROOT.md` e `docs/WORKSPACE-ARCHITECTURE.md`.
