# Kit do editor — B2A Engenharia Imobiliária

Kit para produzir vídeos verticais de regularização no nível de animação/gráficos da referência estudada em 30/12/2026, com arte, texto e identidade próprios da B2A. Técnica se aprende; marca, layout e texto de terceiro não se copiam.

## Comece aqui
1. Leia `LIMITES-E-APROVACAO.md` — regra que vale antes de qualquer peça.
2. Leia `assets/marca.md` — cores, fontes, logo e CTA.
3. Abra `template/index.html` no navegador e aperte **Reproduzir**. É o template viável HTML/Canvas: gancho, contraste casa x matrícula, mapa de etapas, carimbo e tela final, com easing e sincronia por tempo.
4. Faça a primeira tarefa: `treino/tarefa-01-gancho-averbacao.md`.
5. Confira com `checklist-rubrica.md` antes de mostrar.

## Estrutura
- `assets/` — logo transparente oficial da Imobiliária, marca (cores/fontes) em `.md`, `.json` e `.css`.
- `biblioteca/icones/` — ícones SVG próprios: casa, matrícula, IPTU, planta, Prefeitura, cartório, banco, check, alerta, conversa.
- `biblioteca/carimbos/` — carimbos SVG próprios: divergente, regularizado, sem baixa, averbado.
- `biblioteca/cartoes/` — cartões SVG próprios: documento, números divergentes, etapa, CTA WhatsApp.
- `template/` — template HTML/Canvas + roteiro em JSON + script FFmpeg para fechar o MP4 com narração.
- `treino/` — plano de 4 semanas e tarefa 01 (gancho 0–5s, tema averbação).
- `entregas/` — onde o editor deixa MP4, capa, projeto e roteiro de cada entrega.
- `checklist-rubrica.md` — conferência e nota mínima.
- `LIMITES-E-APROVACAO.md` — o que pode, o que não pode, fluxo de aprovação.

## Ferramentas
- **Agora (custo baixo):** navegador para o template Canvas + FFmpeg para juntar narração e exportar MP4 1080x1920.
- **Evolução:** Remotion (animação programável em React) ou After Effects, reusando a mesma biblioteca SVG e o mesmo roteiro JSON. Trocar a ferramenta não muda marca, estrutura nem limites.
- **Vetor:** Figma/Illustrator para evoluir ícones e cartões; manter SVG como formato de troca.
- **Áudio:** narração gravada ou voz sintética em português; música baixa sob a voz; efeitos pontuais (carimbo, clique).

## Padrão da peça
1080x1920, 20–25s, gancho de dor em 0–2s, uma ideia por tela, movimento com easing e função, elemento entrando na palavra da narração, Ribeirão Preto e região cedo, CTA caso + nº do IPTU cedo e no fecho, logo transparente pequeno, nunca em caixa preta.
