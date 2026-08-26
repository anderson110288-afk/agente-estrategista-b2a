# html-css-renderer

Engine ativa e parametrizada para materializar Art Direction Packages em HTML/CSS/SVG com Playwright. Não depende de Bannerbear.

Contrato: `render.js --spec RENDER-SPEC.json --manifest PRODUCTION-MANIFEST.json`. A especificação informa job, pacotes, assets, formato, canvas, safe zones, slides e output canônico. O renderizador produz PNGs, diagnóstico DOM e Production Manifest; não decide copy, crop ou hierarquia.
