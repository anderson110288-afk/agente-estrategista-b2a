# Ferramentas conhecidas

## Ferramenta: render.ps1

**Status:** BLOCKED_BY_CONFIGURATION quando `BANNERBEAR_API_KEY` estiver ausente; caso contrário, Em validação  
**Caminho:** `../../B2A-STORY-001/render.ps1`

**Função:** compor e exportar o benchmark `B2A-STORY-001` como imagem PNG vertical.

**Entrada:** fotografia JPG da Obra C.R. O caminho da mídia está atualmente fixo no script como `C:\Users\USER\Downloads\1000744921.jpg`.

**Saída:** PNG de 1080 × 1920 px. O caminho atual de saída está fixo como `C:\Users\USER\Documents\MARKETING\B2A-STORY-001\B2A-STORY-001.png`.

**Dependências:** Windows PowerShell, .NET `System.Drawing`, fonte Segoe UI e acesso local à mídia de entrada.

**Formatos:** entrada JPG compatível com `System.Drawing`; saída PNG. O script atual implementa somente o Story `B2A-STORY-001`.

**Intervenção manual:** baixa para repetir o benchmark no mesmo ambiente; média para trocar mídia, textos ou caminhos, pois o script ainda não recebe parâmetros.

**Limitações:** caminhos absolutos; layout e textos fixos; não usa Montserrat ou Inter; dependente do Windows; ainda não é uma ferramenta genérica.

**Custo:** gratuito.

## Candidatos a teste

- **Canva:** `CANDIDATO A TESTE`; integração e acesso não confirmados neste protótipo.
- **Ferramentas externas de imagem/vídeo:** `CANDIDATO A TESTE` até acesso, custo e preservação de mídia serem verificados.

## Engines

Cada teste deve registrar `ENGINE`, `MODO`, `RESULTADO`, `TEMPO`, `CUSTO`, `FIDELIDADE`, `QUALIDADE` e `LIMITAÇÕES`.

- `bannerbear`: API externa; estado depende da presença da credencial.
- `local-renderer`: determinístico; `READY` para templates aprovados e layouts conhecidos; `PARTIAL/INADEQUATE` para exploração criativa sofisticada.
- `creatomate`: `CANDIDATO A TESTE`.

## Ferramenta: Bannerbear API v5

**Status:** Em validação  
**Script:** `tools/run-bannerbear-benchmark.ps1`

**Função:** enviar a fotografia original como asset, criar ou atualizar um template por API, gerar o Story e baixar o PNG final.

**Entrada:** pacote fixo `tests/B2A-STORY-001.md`, fotografia JPG original e `BANNERBEAR_API_KEY` carregada do ambiente ou do arquivo `.env` local ignorado pelo Git.

**Saída:** `outputs/B2A-STORY-001/B2A-STORY-001-bannerbear.png`, em 1080 × 1920 px.

**Dependências:** conexão com a internet, chave v5 com permissões `assets:read/write`, `image_templates:read/write` e `images:read/write`, Windows PowerShell e cota Bannerbear disponível.

**Formatos validados:** entrada JPG e saída PNG para Instagram Story.

**Intervenção manual:** baixa no primeiro setup; nenhuma para repetir a renderização usando o UID do template existente.

**Automação:** API completa para upload, template, renderização assíncrona, polling e download. O fluxo não exigiu ação no painel.

**Lote validado:** `tools/run-bannerbear-variants.ps1` gerou seis composições em uma chamada ao endpoint `/v5/batches`, com polling e download automáticos; 6 de 6 itens foram concluídos.

**Limitações:** serviço externo e sujeito a cota; a primeira renderização revelou que scripts sem BOM no Windows PowerShell 5 exigem construção Unicode explícita; o script atual ainda contém o briefing e o layout do benchmark, não sendo um renderizador genérico.

**Custo do teste:** sem cobrança direta observada; consumiu cota do workspace.
