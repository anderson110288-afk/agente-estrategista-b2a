# Protótipo local — Produtor de Conteúdo B2A

Protótipo pequeno e isolado do Agente 2. Ele recebe um pacote editorial pronto, valida a entrada, produz com uma ferramenta disponível, registra o teste e aguarda aprovação humana.

Não há integração com Hermes, publicação automática ou serviço externo.

## Estrutura

- `SOUL.md`: identidade e limites permanentes.
- `SKILL.md`: procedimento operacional reutilizável.
- `MEMORY.md`: aprendizados curtos e confirmados.
- `TOOLS.md`: ferramentas reais e candidatos a teste.
- `tests/`: benchmark fixo e avaliações por ferramenta.
- `outputs/`: destino preferencial de peças futuras.
- `templates/`: reservado a templates aprovados.
- `tools/`: reservado a ferramentas locais que forem incorporadas no futuro.

## Executar manualmente o primeiro teste

Pré-requisitos:

1. Windows PowerShell com `.NET System.Drawing`.
2. Fotografia original em `C:\Users\USER\Downloads\1000744921.jpg`.
3. Script existente em `C:\Users\USER\Documents\MARKETING\B2A-STORY-001\render.ps1`.

No PowerShell, a partir da raiz `MARKETING`, execute:

```powershell
& '.\B2A-STORY-001\render.ps1'
```

O arquivo será salvo em:

```text
C:\Users\USER\Documents\MARKETING\B2A-STORY-001\B2A-STORY-001.png
```

O resultado continua `DRAFT` até aprovação humana. Depois da decisão, atualize o estado no resultado do teste e registre em `MEMORY.md` apenas o aprendizado comprovado.

### Executar o teste no Bannerbear

Com `BANNERBEAR_API_KEY` disponível no ambiente ou no `.env` local:

```powershell
& '.\agents\b2a-content-producer\tools\run-bannerbear-benchmark.ps1' `
  -TemplateUid '6kLDKAGeM7aGQ14wzy'
```

O UID evita duplicar o template já criado. O script faz upload deduplicado da fotografia, atualiza o template, solicita a renderização, aguarda a conclusão e baixa o PNG para `outputs/B2A-STORY-001/`.

## Segurança

Não armazene tokens ou credenciais na documentação, em código ou logs. Se uma ferramenta futura exigir configuração, use `.env.local`, mantenha-o ignorado e acrescente somente nomes de variáveis sem valores ao `.env.example`.
