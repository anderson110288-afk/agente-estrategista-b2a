// Tipos do sistema de DNA de Marca
export interface BrandDNA {
  id?: string;
  user_id?: string;
  step_index: number;
  raw_responses: Record<string, string>;
  validated_dna: ValidatedDNA;
  master_briefing?: string;
  created_at?: string;
  updated_at?: string;
}

export interface ValidatedDNA {
  // Sprint 1 — Identidade
  niche?: string;
  common_enemy?: string;
  unique_mechanism?: string;
  // Sprint 2 — Avatar
  main_fear?: string;
  main_desire?: string;
  avatar_profile?: string;
  // Sprint 3 — Oferta
  primary_angle?: string;
  secondary_angle?: string;
  proof_element?: string;
  // Sprint 4 — Canais
  primary_channel?: string;
  content_format?: string;
  narrative_style?: string;
}

export interface DNAOutput {
  system_status: "STRATEGY_LOCKED";
  dna_snapshot: {
    brand_voice: string;
    core_angle: string;
    target_pain: string;
  };
  instructions_for_agents: {
    copywriter: string;
    social_media: string;
    ads_expert: string;
  };
}

// Estrutura de uma questão do diagnóstico
export interface DiagnosticQuestion {
  id: string;
  sprint: 1 | 2 | 3 | 4;
  question: string;
  why: string;
  choices: DiagnosticChoice[];
}

export interface DiagnosticChoice {
  letter: "A" | "B" | "C";
  title: string;
  description: string;
  value: string;
}

// Estado do chat
export type MessageRole = "agent" | "user" | "system";

export interface ChatMessage {
  id: string;
  role: MessageRole;
  content: string;
  questionId?: string;
  choices?: DiagnosticChoice[];
  whyText?: string;
  isLockPrompt?: boolean;
  isLoading?: boolean;
  timestamp: Date;
}

export type SprintStatus = "pending" | "active" | "locked";

export interface SprintState {
  sprint: 1 | 2 | 3 | 4;
  label: string;
  status: SprintStatus;
}
