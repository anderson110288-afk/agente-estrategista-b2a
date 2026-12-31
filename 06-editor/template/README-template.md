# Template HTML/Canvas + FFmpeg

Motor viável agora, sem instalar nada além do navegador e do FFmpeg. A mesma estrutura (roteiro JSON + biblioteca SVG + marca) migra depois para Remotion ou After Effects sem refazer o sistema.

## Usar
1. Abra `index.html` no navegador.
2. **Reproduzir** roda a peça de 25s em 540x960 na tela (metade de 1080x1920, mesma proporção).
3. Troque o bloco `VIDEO` no topo do arquivo: tema, títulos, apoios e tempos das cenas. Não mexa nas funções de desenho sem necessidade.
4. **Gravar WebM** captura o canvas em tempo real (25s). Grave com a aba em foco.
5. Junte a narração: `./fechar-mp4.sh gravacao.webm narracao.mp3 entregas/peca.mp4`
6. Exporte a capa do quadro do gancho (botão **Baixar capa do gancho**) ou de um frame limpo.

## O que o template já faz
- Gancho 0–2s com contraste casa x matrícula e título grande.
- Zoom guiado 2–5s no documento, destaque no campo divergente e carimbo com impacto.
- Faixa de contato discreta desde o início e CTA falado previsto no roteiro (~5s).
- Mapa 7–16s com linha se desenhando (stroke reveal) e etapas em stagger.
- Erro x acerto 16–20s com semântica de cor.
- Tela final 20–25s com logo em cartão claro e botão verde de CTA.
- Easing em todas as entradas; logo transparente pequeno no canto, nunca em caixa preta.

## Limites honestos
- Gravação do navegador é tempo real e pode variar com a máquina; confira o WebM antes de fechar.
- Fonte da marca (Montserrat/Inter) precisa estar instalada para o render final sair na identidade; sem ela, cai no fallback do sistema.
- Narração não vem do template: grave ou gere voz sintética em português e sincronize pelos tempos do `roteiro-exemplo.json`.
- Nada aqui publica. Prévia vai para conferência e aprovação de Anderson.
