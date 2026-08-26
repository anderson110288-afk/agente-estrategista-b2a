# Protótipo local — Diretor de Arte B2A

Agente isolado que transforma um pacote editorial aprovado em um **Art Direction Package**. Ele não renderiza e não substitui o Editor nem o Produtor.

## Fluxo testado

```text
Pacote editorial + mídia real
              ↓
Diretor de Arte B2A
              ↓
Art Direction Package
              ↓
Produtor de Conteúdo B2A
              ↓
Peça DRAFT
```

## Estrutura

- `SOUL.md`: identidade e fronteiras.
- `SKILL.md`: processo operacional de direção de arte.
- `MEMORY.md`: aprendizados visuais aprovados.
- `references/`: fundamentos e fontes profissionais.
- `tests/`: entradas fixas de benchmark.
- `outputs/`: Art Direction Packages entregues ao Produtor.

## Referências utilizadas

- [IBM Carbon 2x Grid](https://carbondesignsystem.com/elements/2x-grid/overview/): unidade espacial e ritmo de grid.
- [W3C — Contrast Minimum](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html): contraste de texto comum e grande.
- [W3C — Designing for Web Accessibility](https://www.w3.org/WAI/tips/designing/): contraste sobre imagens e legibilidade.
- [Adobe — Photography Composition](https://www.adobe.com/creativecloud/photography/technique/composition.html): linhas, espaço negativo, equilíbrio e crop.

Os materiais não foram copiados como skill. Seus princípios operacionais foram sintetizados e adaptados à mídia documental e à identidade B2A.

## Benchmark inicial

Entrada: `tests/B2A-STORY-002.md`.  
Saída: `outputs/B2A-STORY-002-art-direction.md`.

O handoff ao Produtor ocorre pelo arquivo de saída; o protótipo do Produtor não foi modificado.
