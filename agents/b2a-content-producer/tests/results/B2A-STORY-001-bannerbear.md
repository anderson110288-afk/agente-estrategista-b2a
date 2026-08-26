# Resultado — B2A-STORY-001 — Bannerbear

**Estado da peça:** `DRAFT`

**Ferramenta:** Bannerbear API v5  
**Template UID:** `6kLDKAGeM7aGQ14wzy`  
**Asset UID:** `WgnANPvyaLzDwmQxGK`  
**Render final UID:** `mew39YVOPZZxJKDyL0`

**Resultado visual:** 9/10  
**Obediência ao briefing:** 10/10  
**Preservação da mídia:** 10/10  
**Textos:** 10/10  
**Intervenção manual:** Baixa no setup inicial; nenhuma na repetição  
**Automatizável:** Sim  
**Custo:** sem cobrança direta observada; uso de cota Bannerbear

**Pontos fortes:** API v5 permitiu upload da fotografia, criação integral do template, fontes Montserrat e Inter, renderização, polling e download sem ação no painel. A dimensão final é exatamente 1080 × 1920 px e a fotografia documental foi preservada com crop e ajustes leves.

**Limitações:** dependência de serviço externo, credencial e cota; template específico do benchmark; primeira tentativa apresentou caracteres corrompidos pela leitura ANSI do Windows PowerShell 5. O script foi corrigido para construir caracteres Unicode explicitamente e a segunda renderização ficou íntegra.

**Publicável sem edição:** Sim, sujeito à aprovação humana obrigatória.  
**Status:** Continuar testando.

**Arquivo produzido:** `../../outputs/B2A-STORY-001/B2A-STORY-001-bannerbear.png`

## Fluxo executado

1. Consulta à documentação oficial v5 e ao esquema OpenAPI.
2. Validação da autenticação e dos escopos da chave.
3. Upload deduplicado da fotografia original em `/v5/assets`.
4. Criação programática do template 1080 × 1920 em `/v5/image_templates`.
5. Solicitação da imagem em `/v5/images`.
6. Polling até `completed` e download do PNG.
7. Correção da serialização Unicode e atualização do mesmo template.

Nenhuma etapa exigiu ação humana no painel do Bannerbear. A peça permanece `DRAFT`.
