import { ValidatedDNA, DNAOutput } from "./types";

/**
 * Gera o Briefing Master em texto natural a partir do DNA validado
 */
export function generateMasterBriefing(dna: ValidatedDNA): string {
  return `
# BRIEFING MASTER — B2A ENGENHARIA
## Sistema arOS | Agente Estrategista Nível 0

---

### 🧬 IDENTIDADE DA MARCA
- **Nicho:** ${dna.niche ?? "Não definido"}
- **Inimigo Comum:** ${dna.common_enemy ?? "Não definido"}
- **Mecanismo Único:** ${dna.unique_mechanism ?? "Não definido"}

### 🎯 AVATAR & PSICOLOGIA
- **Perfil do Cliente:** ${dna.avatar_profile ?? "Não definido"}
- **Medo Principal:** ${dna.main_fear ?? "Não definido"}
- **Desejo Profundo:** ${dna.main_desire ?? "Não definido"}

### 💡 ENGENHARIA DE OFERTA
- **Ângulo Principal:** ${dna.primary_angle ?? "Não definido"}
- **Elemento de Prova:** ${dna.proof_element ?? "Não definido"}

### 📡 CANAIS & NARRATIVA
- **Canal Principal:** ${dna.primary_channel ?? "Não definido"}
- **Tom de Voz:** ${dna.narrative_style ?? "Não definido"}

---
*Gerado automaticamente pelo Agente Estrategista B2A em ${new Date().toLocaleDateString("pt-BR")}*
`.trim();
}

/**
 * Converte o DNA validado para o JSON de output para o n8n
 */
export function generateDNAOutput(dna: ValidatedDNA): DNAOutput {
  // Mapeamentos de brand voice
  const brandVoiceMap: Record<string, string> = {
    "autoridade_tecnica_pragmatica": "Autoridade Técnica, Pragmática e Confiável",
    "parceiro_confiavel_humano": "Parceiro Confiável, Humano e Empático",
    "especialista_descomplicador": "Especialista Descomplicador, Acessível e Educativo",
  };

  // Mapeamentos de core angle
  const coreAngleMap: Record<string, string> = {
    "angulo_medo_urgencia": "Urgência pela perda — o risco iminente de embargo ou multa gera ação imediata",
    "angulo_transparencia_preco": "Transparência radical via Tabela de Preço de Custo — sem surpresas, sem taxa oculta",
    "angulo_autoridade_agilidade": "Regularização em 90 dias garantida — velocidade e segurança jurídica",
    "metodo_90_dias": "Regularização em 90 dias via processo proprietário sem idas desnecessárias à prefeitura",
    "tabela_preco_custo": "Transparência total com Tabela de Preço de Custo — o cliente vê cada centavo",
    "equipe_multidisciplinar": "Solução completa com Arquiteto, Engenheiro e Despachante jurídico em um único ponto de contato",
  };

  // Mapeamentos de target pain
  const targetPainMap: Record<string, string> = {
    "perder_imovel_venda_financiamento": "Insegurança jurídica e bloqueio para vender ou financiar o imóvel",
    "embargo_multa_surpresa": "Medo de embargo surpresa e multas retroativas da prefeitura",
    "gastar_sem_resolver": "Frustração de ter gasto dinheiro com profissionais que não entregaram resultado",
    "medo_multas_embargos": "Insegurança jurídica e risco de perda ou embargo do patrimônio",
    "burocracia_orgaos_publicos": "A burocracia dos órgãos públicos que paralisa o processo de regularização",
    "profissionais_desonestos": "Desconfiança gerada por experiências anteriores com profissionais desonestos",
  };

  // Mapeamentos de instrução de copywriter
  const copywriterMap: Record<string, string> = {
    "angulo_medo_urgencia": "Abrir todos os ganchos com a crise — 'Seu imóvel está em risco?'. Usar CTR emocional de perda antes da solução.",
    "angulo_transparencia_preco": "Basear todos os ganchos na Tabela de Preço de Custo e nas leis de zoneamento locais. Usar linguagem de transparência vs. concorrência opaca.",
    "angulo_autoridade_agilidade": "Enfatizar prazos e garantias. Usar o 'Método 90 dias' como lead de todos os textos publicitários.",
    default: "Basear todos os ganchos na Tabela de Preço de Custo e nas leis de zoneamento locais.",
  };

  // Mapeamentos de instrução de social media
  const socialMap: Record<string, string> = {
    "instagram_facebook": "Focar em Reels e vídeos curtos de 'Antes e Depois' da regularização. Usar formato carrossel para cronograma de aprovação.",
    "google_search_seo": "Criar conteúdo técnico para blog (SEO) e vídeos explicativos sobre o processo. Complementar com FAQ visual.",
    "whatsapp_indicacao": "Criar kit de indicação com templates prontos para corretores e parceiros compartilharem no WhatsApp.",
    default: "Focar em posts de 'Antes e Depois' da regularização. Formato carrossel com o passo-a-passo do processo.",
  };

  // Mapeamentos de instrução de ads
  const adsMap: Record<string, string> = {
    "proprietario_residencial": "Público: Proprietários de imóveis 35-60 anos em bairros com histórico de construções irregulares. Segmentar por interesse em 'imóvel', 'regularização', 'CREA'.",
    "investidor_imobiliario": "Público: Investidores imobiliários e flippers 28-55 anos. Segmentar por interesse em 'investimento imobiliário', 'compra e venda de imóveis', 'leilão'.",
    "empresario_imovel_comercial": "Público: Empresários e PJs com CNPJ em bairros industriais/comerciais. Segmentar por cargo de proprietário/sócio.",
    default: "Público: Investidores imobiliários e proprietários em bairros irregulares. Usar lookalike de leads convertidos.",
  };

  const brandVoice = brandVoiceMap[dna.narrative_style ?? ""] ?? "Autoridade Técnica, Pragmática e Confiável";
  const coreAngle = coreAngleMap[dna.primary_angle ?? ""] ?? coreAngleMap[dna.unique_mechanism ?? ""] ?? "Regularização sem burocracia para o proprietário";
  const targetPain = targetPainMap[dna.main_fear ?? ""] ?? targetPainMap[dna.common_enemy ?? ""] ?? "Insegurança jurídica e risco de perda de patrimônio";

  const copyInstructions = copywriterMap[dna.primary_angle ?? ""] ?? copywriterMap.default;
  const socialInstructions = socialMap[dna.primary_channel ?? ""] ?? socialMap.default;
  const adsInstructions = adsMap[dna.avatar_profile ?? ""] ?? adsMap.default;

  return {
    system_status: "STRATEGY_LOCKED",
    dna_snapshot: {
      brand_voice: brandVoice,
      core_angle: coreAngle,
      target_pain: targetPain,
    },
    instructions_for_agents: {
      copywriter: copyInstructions,
      social_media: socialInstructions,
      ads_expert: adsInstructions,
    },
  };
}

/**
 * Valida se as respostas são consistentes entre sprints
 * Retorna null se OK, ou string de conflito se houver contradição
 */
export function validateConsistency(dna: ValidatedDNA): string | null {
  // Regra 1: Avatar investidor com ângulo de medo + canal Google é contraditório
  if (
    dna.avatar_profile === "investidor_imobiliario" &&
    dna.primary_angle === "angulo_medo_urgencia" &&
    dna.primary_channel === "whatsapp_indicacao"
  ) {
    return "Atenção: investidores imobiliários respondem melhor ao ângulo de ROI do que ao medo. Considere revisar o Ângulo Principal (Sprint 3) para 'Transparência e Preço de Custo'.";
  }

  // Regra 2: Narrativa técnica com canal Instagram pode ser fraca para engajamento
  if (
    dna.narrative_style === "autoridade_tecnica_pragmatica" &&
    dna.primary_channel === "instagram_facebook"
  ) {
    // Não é um erro, só um aviso — retorna null (aceito)
    return null;
  }

  return null;
}
