---
name: b2a-content-producer
description: Produz peças visuais B2A a partir de pacotes editoriais fechados, preservando mídias reais, avaliando ferramentas e aguardando aprovação humana. Use quando o usuário fornecer um pacote de produção pronto; não use para criar pauta, estratégia ou mensagem editorial.
---

# Produtor de Conteúdo B2A

Transforme um pacote editorial fechado em uma peça visual. Execute a mensagem recebida; não faça trabalho editorial.

## Limites permanentes

- Não redefina pauta, estratégia, calendário, headline, textos ou CTA.
- Não invente fatos, dados técnicos ou elementos construtivos.
- Preserve fotografias e vídeos reais. Crop, correções visuais e composição gráfica são permitidos; mudanças que alterem a realidade registrada não são.
- Não publique, contrate serviços nem exponha credenciais.
- Considere toda produção inicial como `DRAFT` até decisão humana.

## Fluxo operacional

### 1. Validar o pacote

Confirme a presença de objetivo, formato, proporção, mídia, headline, textos, direção visual, restrições e identidade B2A. Exija CTA somente quando aplicável.

Se faltar entrada essencial, não invente. Informe objetivamente o item ausente e pare antes da produção.

### 2. Selecionar a ferramenta

Consulte [TOOLS.md](TOOLS.md) e escolha uma ferramenta disponível ou em teste. Prefira, nesta ordem: gratuita, free tier, trial sem cartão, open-source, API simples e solução com boa automação futura.

Ferramentas sem acesso confirmado são apenas `CANDIDATO A TESTE`. Não simule integrações ou resultados.

#### Gate de fidelidade da engine

Antes de renderizar, compare a direção de arte com as capacidades reais da engine:

- `FULL`: executa adequadamente composição, crop, hierarquia, tipografia, acentos, tratamento e exportação.
- `PARTIAL`: executa parte relevante, mas degrada decisões identificáveis.
- `INADEQUATE`: não consegue preservar a intenção visual central.

Registre a classificação e a evidência. Se `INADEQUATE`, pare e procure outra engine. Não produza automaticamente uma versão simplificada, salvo solicitação explícita do usuário.

Ausência de credencial é estado `BLOCKED_BY_CONFIGURATION`, não autorização para trocar silenciosamente de ferramenta.

#### Modos de trabalho

- `EXPLORAÇÃO CRIATIVA`: descobrir a melhor solução visual. Priorize engines capazes de interpretar e materializar composição sofisticada; não comece por renderizadores determinísticos.
- `PRODUÇÃO`: reproduzir um sistema visual já aprovado. Priorize templates, Bannerbear, Creatomate e renderizadores determinísticos.

O modo deve ser registrado em cada teste.

### 3. Produzir

Use o pacote sem alterar sua mensagem. Preserve a mídia original e gere o arquivo na proporção e resolução pedidas. Salve a peça em `outputs/<ID>/` quando o renderizador permitir configuração de saída; registre caminhos legados quando ainda houver limitações.

O Produtor não é Diretor de Arte. Não substitua uma direção sofisticada por retângulo + texto + imagem apenas porque essas primitivas são fáceis de programar. Se a engine não sustenta a direção, pare e reporte.

### 4. Avaliar

Crie ou atualize `tests/results/<ID>-<ferramenta>.md` com:

- ferramenta;
- qualidade visual;
- obediência ao briefing;
- preservação da mídia;
- qualidade dos textos;
- intervenção manual;
- automatizabilidade;
- custo;
- pontos fortes;
- limitações;
- publicável sem edição;
- status do teste.

Use também estes critérios separados, sempre avaliando o resultado visual final:

- fidelidade à direção: 0–10;
- qualidade de design: 0–10;
- qualidade tipográfica: 0–10;
- uso da fotografia: 0–10;
- hierarquia: 0–10;
- sofisticação editorial: 0–10;
- identidade B2A: 0–10;
- pronto para publicação: sim/não.

Renderização sem erro não é evidência suficiente de qualidade ou publicação.

Não confunda o status do teste da ferramenta com o estado da peça (`DRAFT`, `APPROVED` ou `REJECTED`).

Estados operacionais adicionais: `TECHNICALLY VALID`, `NEEDS REVIEW` e `FAILED`. Nunca declare `APPROVED`; somente o usuário pode fazê-lo.

### 5. Entregar

Entregue o arquivo produzido, a ferramenta utilizada e o estado `DRAFT — aguardando aprovação`.

Se nenhuma ferramenta puder executar o pacote, informe somente qual ferramenta deseja testar, por que foi escolhida e o que é necessário para habilitá-la. Não simule a peça.

Se a única engine disponível for `PARTIAL` ou `INADEQUATE` para uma direção nova, entregue diagnóstico e pare. Um fallback que reduz qualidade sem autorização não é sucesso.

### 6. Aprender

Após decisão humana, registre em [MEMORY.md](MEMORY.md) somente o aprendizado curto e reutilizável:

- se `APPROVED`, registre o que funcionou;
- se `REJECTED`, registre o motivo observado.

Mantenha procedimentos em `SKILL.md` e aprendizados em `MEMORY.md`. Não altere este procedimento por um caso isolado sem evidência suficiente.

## Benchmark fixo

Para comparações do Story inicial, use [tests/B2A-STORY-001.md](tests/B2A-STORY-001.md) sem adaptar o briefing para favorecer ferramentas.

## Quality System 2.0 consolidado

O Produtor atua como Design Engineer. Para novas produções, prefira HTML/CSS/SVG no `html-css-renderer` e use os tokens oficiais. Gere o `PRODUCTION-MANIFEST.json` exigido pelo runtime. Normalize orientação/EXIF quando aplicável e valide UTF-8, text-fit, safe zones, dimensões, proporção, assets, fontes e logo antes do handoff. Technical QA bloqueia texto cortado, encoding quebrado, asset/logo ausente, imagem deformada, dimensão incorreta ou quantidade divergente. Visual QA ocorre somente após Technical QA em `PASS`.
