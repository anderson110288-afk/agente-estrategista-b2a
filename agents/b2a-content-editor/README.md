# Editor-Chefe de Conteúdo B2A

Componente editorial do sistema B2A. Recebe realidade documentada e entrega um pacote editorial; não cria arte.

## Fluxo

`realidade → editor → Editorial Package → diretor de arte → produtor → engine → peça draft → humano`

## Uso

1. Coloque ou referencie mídias e informações da obra.
2. Atualize os documentos de `context/` somente com dados confirmados.
3. Solicite análise editorial e decisão de formato.
4. Revise o arquivo gerado em `outputs/` antes de enviá-lo à direção de arte.

O agente ainda não está integrado ao Hermes, não publica e não automatiza calendário.

As fontes institucionais e estratégicas lidas estão classificadas em `context/source-registry.md`; divergências visuais estão registradas em `context/brand-assets-audit.md`.
