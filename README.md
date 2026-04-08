# Agente Estrategista B2A — Sistema arOS

## Contexto do Projeto

**Missão:** Agente Nível 0 do sistema arOS de marketing da B2A Engenharia.
**Filosofia:** Zero Prompt™ — extrai o DNA do negócio para que o usuário nunca escreva prompts manuais.

## Arquitetura

```
app/
├── page.tsx                 ← Landing page
├── diagnostico/page.tsx     ← Chat com os 4 Sprints
├── dna/page.tsx             ← Painel de resultados (DNA travado)
└── api/dna/save/route.ts   ← API: salvar DNA no Supabase

lib/
├── types.ts                 ← Tipos TypeScript (BrandDNA, ChatMessage, etc.)
├── questions.ts             ← Banco de 10 questões dos 4 Sprints
├── dna-engine.ts            ← Gerador de output e validador de consistência
└── supabase.ts              ← Cliente Supabase e CRUD

supabase/migrations/
└── 20260408_brand_dna.sql  ← Migration da tabela brand_dna

workflow_agente_estrategista.json  ← Workflow n8n pronto para importar
```

## Os 4 Sprints de Descoberta

| Sprint | Tema | Questões |
|--------|------|----------|
| 1 | Identidade Profunda | Nicho, Inimigo Comum, Mecanismo Único |
| 2 | Avatar & Psicologia | Medo Principal, Desejo Profundo, Perfil |
| 3 | Engenharia de Oferta | Ângulo de Venda, Elemento de Prova |
| 4 | Canais & Narrativa | Canal Principal, Tom de Voz |

## Regras para o Agente (AGENTS.md)

1. **O agente é o gerente** — nunca deixa o usuário avançar com respostas contraditórias
2. **Cada sprint termina com confirmação** — "Travar Sprint X? [Sim/Não]"
3. **3 opções inteligentes** por pergunta (frameworks: StoryBrand, One Thing, Blue Ocean)
4. **Explicação do porquê** — cada pergunta tem uma justificativa estratégica
5. **Output final travado** — JSON para o n8n ativar os 3 agentes (Copywriter, Social, Ads)

## Setup

```bash
# 1. Instalar dependências
npm install

# 2. Configurar variáveis de ambiente
cp .env.example .env.local
# Editar .env.local com suas chaves

# 3. Executar migration no Supabase
# → Copiar supabase/migrations/20260408_brand_dna.sql
# → Executar no SQL Editor do Supabase

# 4. Importar workflow no n8n
# → n8n > Import > workflow_agente_estrategista.json

# 5. Rodar localmente
npm run dev
```

## Fluxo n8n

```
Webhook → Validar DNA → Salvar Supabase
                     ↓ (paralelo)
              Agente Copywriter
              Agente Social Media  → Merge → Email Resumo → Resposta
              Agente Ads Expert
```

## Stack

- **Frontend:** Next.js 15 + TypeScript + CSS vanilla
- **Backend:** Supabase (PostgreSQL + RLS)
- **Automação:** n8n (workflow pre-configurado)
- **Deploy:** Vercel
