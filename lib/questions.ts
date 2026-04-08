import { DiagnosticQuestion } from "./types";

/**
 * BANCO DE QUESTÕES DO DIAGNÓSTICO "GERENTE"
 * Estrutura de 4 Sprints para extração do DNA da B2A Engenharia
 * Baseado nos frameworks: StoryBrand, One Thing, Blue Ocean Strategy
 */

export const DIAGNOSTIC_QUESTIONS: DiagnosticQuestion[] = [
  // ─────────────────────────────────────────
  // SPRINT 1 — IDENTIDADE PROFUNDA
  // ─────────────────────────────────────────
  {
    id: "s1_niche",
    sprint: 1,
    question: "Qual é o negócio **principal** da B2A Engenharia? Seja específico — esse é o ponto de partida de toda a sua comunicação.",
    why: "A clareza do nicho determina **quem vai te achar no Google, quem vai te indicar** e quais palavras-chave vão gerar leads qualificados. Nichos amplos são invisíveis.",
    choices: [
      {
        letter: "A",
        title: "Regularização de Imóveis & Obras",
        description: "Foco em proprietários com construções irregulares — atuação, AVCB, habite-se, licenças retroativas.",
        value: "regularizacao_imoveis_obras"
      },
      {
        letter: "B",
        title: "Projetos e Obras Personalizadas",
        description: "Construção e reforma de imóveis residenciais e comerciais sob medida, do projeto à entrega.",
        value: "projetos_obras_personalizadas"
      },
      {
        letter: "C",
        title: "Consultoria Técnica e Laudos de Engenharia",
        description: "Emissão de laudos, ARTs, perícias e consultoria para construtoras, incorporadoras e particulares.",
        value: "consultoria_tecnica_laudos"
      }
    ]
  },
  {
    id: "s1_enemy",
    sprint: 1,
    question: "Qual é o **maior obstáculo externo** que impede seus clientes de resolver o problema deles antes de te contratar?",
    why: "No framework StoryBrand, o cliente tem um **vilão externo**. Quando você nomeia esse vilão na sua comunicação, o cliente sente que você **entende a dor dele** — isso cria conexão emocional antes mesmo de falar em preço.",
    choices: [
      {
        letter: "A",
        title: "A Burocracia e Lentidão dos Órgãos Públicos",
        description: "Prefeituras, CREA, cartórios — o cliente tentou sozinho e se perdeu no labirinto de exigências.",
        value: "burocracia_orgaos_publicos"
      },
      {
        letter: "B",
        title: "O Medo de Multas, Embargos e Ação Fiscal",
        description: "O cliente convive com a insegurança de ter um imóvel irregular e o risco de perder o bem.",
        value: "medo_multas_embargos"
      },
      {
        letter: "C",
        title: "Profissionais Desonestos ou Incompetentes no Passado",
        description: "Já foi enganado por 'engenheiro' sem registro ou empresa que sumiu com o dinheiro do projeto.",
        value: "profissionais_desonestos"
      }
    ]
  },
  {
    id: "s1_mechanism",
    sprint: 1,
    question: "O que a B2A faz de forma **única** que nenhum concorrente consegue copiar facilmente?",
    why: "O **Mecanismo Único** é o coração da sua oferta irresistível. É o que transforma um serviço comum em uma solução exclusiva. Sem ele, você compete só por preço.",
    choices: [
      {
        letter: "A",
        title: "Método de Regularização em 90 Dias",
        description: "Processo proprietário com checklist de documentação antecipada que elimina idas desnecessárias à prefeitura.",
        value: "metodo_90_dias"
      },
      {
        letter: "B",
        title: "Tabela de Preço de Custo Transparente",
        description: "O cliente vê cada centavo investido. Sem taxa de administração oculta — só o custo real da obra + honorário fixo.",
        value: "tabela_preco_custo"
      },
      {
        letter: "C",
        title: "Equipe Técnica com Especialistas em Múltiplas Áreas",
        description: "Arquiteto, Engenheiro Civil e Despachante jurídico sob o mesmo teto — um ponto de contato para tudo.",
        value: "equipe_multidisciplinar"
      }
    ]
  },

  // ─────────────────────────────────────────
  // SPRINT 2 — AVATAR & PSICOLOGIA
  // ─────────────────────────────────────────
  {
    id: "s2_fear",
    sprint: 2,
    question: "Qual é o **medo que tira o sono** do seu cliente ideal às 3h da manhã?",
    why: "Marketing eficaz não vende sonhos — ele **resolve pesadelos**. Quando você fala diretamente sobre o medo do seu cliente antes de falar em soluções, ele sente que você está dentro da cabeça dele. Isso cria urgência de compra.",
    choices: [
      {
        letter: "A",
        title: "Perder o Imóvel ou não conseguir vender/financiar",
        description: "Sem habite-se, o banco não financia. Sem registro, o comprador desiste. O patrimônio está preso.",
        value: "perder_imovel_venda_financiamento"
      },
      {
        letter: "B",
        title: "Receber uma multa ou ordem de embargo surpresa",
        description: "Uma vizinha reclamou, a prefeitura mandou fiscal. A obra pode ser embargada a qualquer momento.",
        value: "embargo_multa_surpresa"
      },
      {
        letter: "C",
        title: "Gastar muito com engenheiros e não resolver nada",
        description: "Já pagou dois profissionais que prometeram regularizar e só enrolaram. Medo de cair no golpe de novo.",
        value: "gastar_sem_resolver"
      }
    ]
  },
  {
    id: "s2_desire",
    sprint: 2,
    question: "O que seu cliente quer **conquistar** ao resolver o problema — além do óbvio?",
    why: "Além do resultado funcional, existe um **desejo de transformação de identidade**. Quando você captura isso na comunicação, o preço deixa de ser o critério principal da decisão de compra.",
    choices: [
      {
        letter: "A",
        title: "Valorização e Herança Patrimonial",
        description: "Deixar um imóvel regularizado e valorizado para os filhos. Status de 'dono responsável' do patrimônio.",
        value: "valorizacao_heranca_patrimonial"
      },
      {
        letter: "B",
        title: "Tranquilidade e Fim da Insegurança Jurídica",
        description: "Acordar sabendo que o imóvel está 100% em dia, sem pendências ocultas. Paz de espírito total.",
        value: "tranquilidade_seguranca_juridica"
      },
      {
        letter: "C",
        title: "Liberdade para Vender, Alugar ou Financiar",
        description: "Poder monetizar o imóvel da forma que quiser, sem travar em cartório ou banco.",
        value: "liberdade_monetizar_imovel"
      }
    ]
  },
  {
    id: "s2_avatar",
    sprint: 2,
    question: "Qual perfil descreve melhor **80% dos seus clientes** atuais ou ideais?",
    why: "Definir o avatar com precisão permite que você escreva textos, grave vídeos e crie anúncios que parecem feitos para **uma única pessoa**. Quanto mais específico, maior a taxa de conversão.",
    choices: [
      {
        letter: "A",
        title: "Proprietário de Imóvel Residencial (30-60 anos)",
        description: "Comprou ou recebeu herança de um imóvel com construção irregular. Não é do ramo. Quer resolver logo.",
        value: "proprietario_residencial"
      },
      {
        letter: "B",
        title: "Pequeno Investidor Imobiliário (Compra e Vende)",
        description: "Compra imóveis em bairros populares, reforma e revende. Precisa da regularização para dar saída no ativo.",
        value: "investidor_imobiliario"
      },
      {
        letter: "C",
        title: "Empresário com Imóvel Comercial irregular",
        description: "Tem um galpão, loja ou escritório sem AVCB ou habite-se comercial. Precisa para seguro, alvará ou venda.",
        value: "empresario_imovel_comercial"
      }
    ]
  },

  // ─────────────────────────────────────────
  // SPRINT 3 — ENGENHARIA DE OFERTA
  // ─────────────────────────────────────────
  {
    id: "s3_angle",
    sprint: 3,
    question: "Qual é o **ângulo de entrada** mais poderoso para sua oferta? O primeiro contato que o prospect vai ter com a B2A.",
    why: "O ângulo certo reduz a resistência inicial do prospect. Escolher o ângulo errado é a razão pela qual anúncios custam caro e não convertem. Esse é o gatilho de atenção da sua campanha principal.",
    choices: [
      {
        letter: "A",
        title: "Ângulo do Medo / Urgência (Problema → Crise)",
        description: "\"Seu imóvel pode ser embargado amanhã. Você sabia?\" — Força ação imediata pelo gatilho de perda.",
        value: "angulo_medo_urgencia"
      },
      {
        letter: "B",
        title: "Ângulo da Transparência / Preço de Custo",
        description: "\"Veja o custo real de regularizar seu imóvel — sem surpresas.\" — Quebra a desconfiança do cliente que foi enganado antes.",
        value: "angulo_transparencia_preco"
      },
      {
        letter: "C",
        title: "Ângulo da Autoridade / Agilidade Jurídica",
        description: "\"Regularizamos em 90 dias ou devolvemos o dinheiro.\" — Posiciona como a solução mais rápida e confiável do mercado.",
        value: "angulo_autoridade_agilidade"
      }
    ]
  },
  {
    id: "s3_proof",
    sprint: 3,
    question: "Qual elemento de **prova** a B2A tem para sustentar a oferta e eliminar a desconfiança?",
    why: "Toda afirmação de marketing precisa de uma prova. Sem ela, é só mais uma promessa vazia. O tipo de prova que você usa determina qual objeção você elimina primeiro — e qual cliente você atrai.",
    choices: [
      {
        letter: "A",
        title: "Casos Reais com Antes e Depois (Foto + Documento)",
        description: "Imóvel irregular → Habite-se aprovado. Mostrar o documento físico cria prova irrefutável.",
        value: "casos_reais_antes_depois"
      },
      {
        letter: "B",
        title: "Depoimentos em Vídeo de Clientes Satisfeitos",
        description: "O cliente em frente à câmera dizendo como foi o processo e o resultado. Prova social humanizada.",
        value: "depoimentos_video"
      },
      {
        letter: "C",
        title: "Números e Métricas (X obras regularizadas, Y anos de mercado)",
        description: "\"87 obras regularizadas em 2025, 100% aprovadas.\" Prova de autoridade quantitativa.",
        value: "numeros_metricas"
      }
    ]
  },

  // ─────────────────────────────────────────
  // SPRINT 4 — CANAIS & NARRATIVA
  // ─────────────────────────────────────────
  {
    id: "s4_channel",
    sprint: 4,
    question: "Onde o seu avatar passa mais tempo buscando **informação ou solução** para o problema dele?",
    why: "Aparecer no canal errado é como colocar um anúncio de regularização de imóveis numa revista de moda. O canal define o formato do conteúdo, o tom da comunicação e o orçamento de mídia.",
    choices: [
      {
        letter: "A",
        title: "Instagram & Facebook (Vídeos e Reels)",
        description: "Proprietários mais velhos ainda usam muito Facebook. A faixa 35-55 anos está no Instagram. Ideal para Antes/Depois visual.",
        value: "instagram_facebook"
      },
      {
        letter: "B",
        title: "Google (Search Ads + SEO Local)",
        description: "Quem pesquisa 'regularizar imóvel [cidade]' está com intenção de compra. Tráfego mais qualificado e conversão mais alta.",
        value: "google_search_seo"
      },
      {
        letter: "C",
        title: "WhatsApp + Indicação Estruturada",
        description: "Programa de indicação com corretores, despachantes e advogados imobiliários. Canal de menor custo e maior confiança.",
        value: "whatsapp_indicacao"
      }
    ]
  },
  {
    id: "s4_narrative",
    sprint: 4,
    question: "Qual tom de voz define melhor a personalidade da B2A nas redes sociais?",
    why: "O tom de voz é a **personalidade da marca**. Ele define se seu conteúdo vai gerar compartilhamento, se vai criar confiança e se vai diferenciar a B2A de construtoras genéricas. Precisa ser consistente em todos os canais.",
    choices: [
      {
        letter: "A",
        title: "Autoridade Técnica e Pragmática",
        description: "\"Engenharia sem enrolação.\" Direto, educativo, com dados. O engenheiro que explica o que nenhum outro explica.",
        value: "autoridade_tecnica_pragmatica"
      },
      {
        letter: "B",
        title: "Parceiro Confiável e Humano",
        description: "\"A gente cuida do seu patrimônio como se fosse nosso.\" Empático, acessível, conta histórias de transformação.",
        value: "parceiro_confiavel_humano"
      },
      {
        letter: "C",
        title: "Especialista Descomplicador",
        description: "\"Regularização não precisa ser complicada.\" Desmistifica a burocracia com linguagem simples, tutoriais, dicas.",
        value: "especialista_descomplicador"
      }
    ]
  }
];

// Mapeamento de sprints para labels e índices
export const SPRINT_CONFIG = [
  { sprint: 1 as const, label: "Identidade", questionIds: ["s1_niche", "s1_enemy", "s1_mechanism"] },
  { sprint: 2 as const, label: "Avatar", questionIds: ["s2_fear", "s2_desire", "s2_avatar"] },
  { sprint: 3 as const, label: "Oferta", questionIds: ["s3_angle", "s3_proof"] },
  { sprint: 4 as const, label: "Canais", questionIds: ["s4_channel", "s4_narrative"] },
];

export function getQuestionsBySprint(sprint: 1 | 2 | 3 | 4): DiagnosticQuestion[] {
  return DIAGNOSTIC_QUESTIONS.filter(q => q.sprint === sprint);
}

export function getSprintForQuestion(questionId: string): 1 | 2 | 3 | 4 {
  const q = DIAGNOSTIC_QUESTIONS.find(q => q.id === questionId);
  return q?.sprint ?? 1;
}

export function getNextQuestion(currentId: string): DiagnosticQuestion | null {
  const idx = DIAGNOSTIC_QUESTIONS.findIndex(q => q.id === currentId);
  if (idx === -1 || idx >= DIAGNOSTIC_QUESTIONS.length - 1) return null;
  return DIAGNOSTIC_QUESTIONS[idx + 1];
}

export function isLastQuestionOfSprint(questionId: string): boolean {
  const sprint = getSprintForQuestion(questionId);
  const sprintConfig = SPRINT_CONFIG.find(s => s.sprint === sprint);
  if (!sprintConfig) return false;
  const ids = sprintConfig.questionIds;
  return ids[ids.length - 1] === questionId;
}

export function isLastQuestion(questionId: string): boolean {
  return DIAGNOSTIC_QUESTIONS[DIAGNOSTIC_QUESTIONS.length - 1].id === questionId;
}
