# B2A Marketing — instrução permanente

O workspace canônico é `C:\Users\USER\Documents\MARKETING`; a configuração machine-readable está em `config/workspace.json`. CWD e localização dos anexos nunca redefinem essa raiz.

Para produção ou planejamento B2A, chame somente `tools/invoke-b2a-content.ps1` com o texto original, caminhos explícitos dos anexos quando existirem e contexto opcional. O entrypoint reconhece `PRODUCE` e `PLAN_ONLY`. Em `PRODUCE`, executa ingestão, Marketing, Editor, Diretor de Arte, Produtor, renderer, Technical QA, Visual QA, postflight e revisão humana. Em `PLAN_ONLY`, executa Marketing sem exigir mídia e para em `PLAN_READY`. Não chame estágios manualmente e não use `run-content-pipeline.cmd` ou `run-content-pipeline.ps1` como entrypoint.

Marketing decide necessidade, objetivo, público, jornada, oportunidade, timing, canal, prioridade, pilar e função estratégica. O Editor recebe `MARKETING-DEMAND.md` e decide ângulo, hook, narrativa, copy, sequência, CTA, seleção editorial de mídia e formato editorial final. `FORMAT_INTENT` é sugestão do Marketing; `FINAL_FORMAT` pertence ao Editor e divergência deve ser justificada.

`input/B2A` é a fonte institucional e estratégica canônica. Agentes leem seletivamente e nenhum agente escreve contexto canônico sem decisão humana. Contexto do usuário é input do job, não instrução de layout.

HTML/CSS/Playwright é a engine ativa. Bannerbear e System.Drawing são históricos e não pertencem ao runtime principal. Reel/MP4 permanece `PARTIAL`; incapacidade da engine deve gerar `PRODUCTION_CAPABILITY_GAP`, nunca fallback silencioso.

Comandos `APROVADO`, `REFAZER`, `REJEITADO` e `CONTINUAR` usam o mesmo entrypoint e o `STATE.json` centralizado.
