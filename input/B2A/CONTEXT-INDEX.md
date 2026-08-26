# B2A Canonical Context Index

`C:\Users\USER\Documents\MARKETING\input\B2A` é a fonte institucional e estratégica canônica. Este índice aponta para fontes; não replica seu conteúdo.

## Autoridade

| Actor | Access |
|---|---|
| HUMAN OWNER | `READ`, `PROPOSE`, `WRITE_CANONICAL` |
| MARKETING | `READ`, `PROPOSE`, `NO_AUTONOMOUS_CANONICAL_WRITE` |
| EDITOR | `READ_SELECTIVELY`, `NO_CANONICAL_WRITE` |
| ART DIRECTOR | `READ_SELECTIVELY`, `NO_CANONICAL_WRITE` |
| PRODUCER | `READ_TECHNICAL_ONLY`, `NO_CANONICAL_WRITE` |

Aprendizado, hipótese ou recomendação não se torna verdade canônica automaticamente. Em conflito material, registre a divergência e encaminhe ao Human Owner.

## Sources

| CATEGORY | SOURCE | STATUS | USED_BY |
|---|---|---|---|
| COMPANY | `Estrategia/Brand B2A` | `CANONICAL_WITH_VERSION_CAUTION` | Marketing, Editor |
| POSITIONING | `Estrategia/Brand B2A`; `Estrategia/PROMPT-AGENTE-MARKETING-B2A.md` | `CANONICAL` | Marketing, Editor |
| SERVICES | `Estrategia/Brand B2A` | `PARTIAL`; catálogo comercial vigente ausente | Marketing, Editor |
| AUDIENCE | `Estrategia/Estratégia de marketing da B2A.md` | `STRATEGY/HYPOTHESIS`; validar antes de tratar como fato | Marketing, Editor |
| COMMERCIAL | `Estrategia/Brand B2A` | `PARTIAL`; região, ofertas e provas específicas não consolidadas | Marketing, Editor |
| MARKETING STRATEGY | `Estrategia/Estratégia de marketing da B2A.md` | `STRATEGY/RECOMMENDATION` | Marketing |
| CONTENT PILLARS | `Estrategia/PROMPT-AGENTE-MARKETING-B2A.md`; `Estrategia/Estratégia de marketing da B2A.md` | `CANONICAL_WITH_STRATEGIC_NOTES` | Marketing, Editor |
| BRAND VOICE | `Estrategia/PROMPT-AGENTE-MARKETING-B2A.md` | `CANONICAL` | Marketing, Editor |
| VISUAL BRAND | `LOGO_B2A.webp`; `brand/guia-paletas.webp`; `brand/paleta-secundaria.webp`; `Estrategia/PROMPT-AGENTE-MARKETING-B2A.md` | `CANONICAL_WITH_RECORDED_LOGO_CONFLICT` | Art Director, Producer |
| CALENDAR | Nenhuma fonte vigente encontrada | `MISSING/FUTURE` | Marketing |
| CAMPAIGNS | Nenhuma fonte vigente encontrada | `MISSING/FUTURE` | Marketing |
| ASSETS | `input/B2A` e mídias ingeridas por job | `AVAILABLE_WITH_JOB_LEVEL_AUTHORIZATION` | Marketing, Editor, Art Director, Producer |
| PERFORMANCE | Nenhuma base consolidada encontrada | `MISSING/FUTURE`; dados manuais podem ser usados | Marketing |
| OTHER | `Estrategia/LIVRO_DA_B2A.md` | `CANONICAL_INDEX_WITH_EXTERNAL_LINKS` | Marketing, Human Owner |

## Selective loading

- Marketing lê este índice e apenas as fontes que mudam a decisão.
- Editor começa por `MARKETING-DEMAND.md` e consulta apenas voz, audiência, pilar e fatos necessários.
- Art Director recebe Editorial Package e consulta identidade visual e ativos aprovados.
- Producer recebe Art Direction e consulta somente assets, fontes, tokens e regras técnicas.

