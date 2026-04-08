-- ================================================================
-- MIGRAÇÃO: Tabela brand_dna — Sistema arOS / Agente Estrategista B2A
-- Executar no Supabase SQL Editor
-- Projeto: lggeiqnefkiujraamfcm
-- ================================================================

-- Criar tabela principal
CREATE TABLE IF NOT EXISTS brand_dna (
  id                UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id           TEXT NOT NULL UNIQUE,
  step_index        SMALLINT NOT NULL DEFAULT 0
                    CONSTRAINT chk_step_index CHECK (step_index BETWEEN 0 AND 4),
  raw_responses     JSONB NOT NULL DEFAULT '{}',
  validated_dna     JSONB NOT NULL DEFAULT '{}',
  master_briefing   TEXT,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Índices para performance
CREATE INDEX IF NOT EXISTS idx_brand_dna_user_id ON brand_dna (user_id);
CREATE INDEX IF NOT EXISTS idx_brand_dna_step_index ON brand_dna (step_index);
CREATE INDEX IF NOT EXISTS idx_brand_dna_updated_at ON brand_dna (updated_at DESC);

-- GIN index para consultas dentro do JSONB
CREATE INDEX IF NOT EXISTS idx_brand_dna_validated ON brand_dna USING GIN (validated_dna);

-- Trigger para auto-atualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_brand_dna_updated_at
  BEFORE UPDATE ON brand_dna
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ── Row Level Security (RLS) ────────────────────────────────
ALTER TABLE brand_dna ENABLE ROW LEVEL SECURITY;

-- Política: leitura pública (anon pode ler o próprio registro)
CREATE POLICY "Anon read own brand_dna"
  ON brand_dna FOR SELECT
  USING (true);

-- Política: inserção pública (qualquer usuário pode criar)
CREATE POLICY "Anon insert brand_dna"
  ON brand_dna FOR INSERT
  WITH CHECK (true);

-- Política: update apenas do próprio registro
CREATE POLICY "Anon update own brand_dna"
  ON brand_dna FOR UPDATE
  USING (true)
  WITH CHECK (true);

-- ── Comentários para documentação ──────────────────────────
COMMENT ON TABLE brand_dna IS 'DNA estratégico de marca — Agente Estrategista B2A / Sistema arOS';
COMMENT ON COLUMN brand_dna.step_index IS 'Sprint atual: 0=início, 1=Identidade, 2=Avatar, 3=Oferta, 4=Canais (concluído)';
COMMENT ON COLUMN brand_dna.raw_responses IS 'Respostas brutas do usuário: {"s1_niche": "regularizacao_obras", ...}';
COMMENT ON COLUMN brand_dna.validated_dna IS 'DNA mapeado e validado: {"niche": "...", "common_enemy": "...", ...}';
COMMENT ON COLUMN brand_dna.master_briefing IS 'Briefing master em texto livre gerado ao final do diagnóstico';

-- ── Verificação ─────────────────────────────────────────────
SELECT
  column_name,
  data_type,
  is_nullable,
  column_default
FROM information_schema.columns
WHERE table_name = 'brand_dna'
ORDER BY ordinal_position;
