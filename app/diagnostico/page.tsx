"use client";

import { useState, useEffect, useRef, useCallback } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import {
  DIAGNOSTIC_QUESTIONS,
  SPRINT_CONFIG,
  getNextQuestion,
  isLastQuestionOfSprint,
  isLastQuestion,
} from "@/lib/questions";
import { generateDNAOutput, generateMasterBriefing, validateConsistency } from "@/lib/dna-engine";
import { ChatMessage, ValidatedDNA, DiagnosticChoice } from "@/lib/types";

// ─── SPRINT LABELS ─────────────────────────────
const SPRINT_LABELS = ["Identidade", "Avatar", "Oferta", "Canais"];

// ─── INITIAL WELCOME MESSAGE ────────────────────
const WELCOME_MESSAGE: ChatMessage = {
  id: "welcome",
  role: "agent",
  content: `Olá! Sou o **Agente Estrategista B2A** 🧠\n\nFui projetado para extrair o **DNA completo** da sua marca em 4 Sprints de Descoberta. No final, você terá uma estratégia travada e pronta para alimentar todos os seus agentes de marketing automaticamente.\n\n**Como funciona:**\n• Vou te apresentar perguntas estratégicas\n• Para cada pergunta, há 3 opções pré-construídas com frameworks de marketing\n• Você pode escolher uma opção ou escrever sua própria resposta\n• No final de cada Sprint, travamos a estratégia juntos\n\nPronto para começar? Vamos ao **Sprint 1: Identidade Profunda**.`,
  timestamp: new Date(),
};

export default function DiagnosticoPage() {
  const router = useRouter();
  const messagesEndRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);

  const [messages, setMessages] = useState<ChatMessage[]>([WELCOME_MESSAGE]);
  const [currentQuestionIdx, setCurrentQuestionIdx] = useState(0);
  const [awaitingStart, setAwaitingStart] = useState(true);
  const [awaitingLock, setAwaitingLock] = useState(false);
  const [lockSprint, setLockSprint] = useState<number | null>(null);
  const [rawResponses, setRawResponses] = useState<Record<string, string>>({});
  const [validatedDNA, setValidatedDNA] = useState<ValidatedDNA>({});
  const [inputValue, setInputValue] = useState("");
  const [isLoading, setIsLoading] = useState(false);
  const [activeSprint, setActiveSprint] = useState(1);
  const [lockedSprints, setLockedSprints] = useState<number[]>([]);
  const [completed, setCompleted] = useState(false);

  // Auto-scroll
  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages]);

  // Add agent-typed message with simulated delay
  const addAgentMessage = useCallback(
    (msg: Omit<ChatMessage, "id" | "role" | "timestamp">) => {
      return new Promise<void>((resolve) => {
        setIsLoading(true);
        const delay = 900 + Math.random() * 400;
        setTimeout(() => {
          setMessages((prev) => [
            ...prev,
            {
              ...msg,
              id: `agent_${Date.now()}`,
              role: "agent",
              timestamp: new Date(),
            },
          ]);
          setIsLoading(false);
          resolve();
        }, delay);
      });
    },
    []
  );

  // Add user message
  const addUserMessage = useCallback((text: string) => {
    setMessages((prev) => [
      ...prev,
      {
        id: `user_${Date.now()}`,
        role: "user",
        content: text,
        timestamp: new Date(),
      },
    ]);
  }, []);

  // Map question answer to DNA field
  const mapAnswerToDNA = useCallback(
    (questionId: string, value: string): Partial<ValidatedDNA> => {
      const fieldMap: Record<string, keyof ValidatedDNA> = {
        s1_niche: "niche",
        s1_enemy: "common_enemy",
        s1_mechanism: "unique_mechanism",
        s2_fear: "main_fear",
        s2_desire: "main_desire",
        s2_avatar: "avatar_profile",
        s3_angle: "primary_angle",
        s3_proof: "proof_element",
        s4_channel: "primary_channel",
        s4_narrative: "narrative_style",
      };
      const field = fieldMap[questionId];
      if (!field) return {};
      return { [field]: value };
    },
    []
  );

  // Present the next diagnostic question
  const presentQuestion = useCallback(
    async (idx: number) => {
      const question = DIAGNOSTIC_QUESTIONS[idx];
      if (!question) return;

      setActiveSprint(question.sprint);
      await addAgentMessage({
        content: question.question,
        questionId: question.id,
        choices: question.choices,
        whyText: question.why,
      });
    },
    [addAgentMessage]
  );

  // Handle choice selection (button click)
  const handleChoiceSelect = useCallback(
    async (choice: DiagnosticChoice) => {
      if (isLoading || awaitingLock) return;

      const question = DIAGNOSTIC_QUESTIONS[currentQuestionIdx];
      if (!question) return;

      const userText = `**${choice.letter}.** ${choice.title}`;
      addUserMessage(userText);

      const newResponses = { ...rawResponses, [question.id]: choice.value };
      const newDNA = { ...validatedDNA, ...mapAnswerToDNA(question.id, choice.value) };
      setRawResponses(newResponses);
      setValidatedDNA(newDNA);

      // Check if last question of sprint → lock prompt
      if (isLastQuestionOfSprint(question.id)) {
        setLockSprint(question.sprint);
        setAwaitingLock(true);
        await addAgentMessage({
          content: `Excelente escolha! Você definiu **${choice.title}** como o ponto central desta dimensão estratégica.\n\nConcluímos todas as questões do **Sprint ${question.sprint}: ${SPRINT_LABELS[question.sprint - 1]}**.\n\n⚠️ Podemos **travar esta parte da estratégia** para a B2A Engenharia e avançar para o próximo Sprint?`,
          isLockPrompt: true,
        });
      } else if (isLastQuestion(question.id)) {
        // All done
        await handleAllAnswered(newResponses, newDNA);
      } else {
        setCurrentQuestionIdx((prev) => prev + 1);
        await presentQuestion(currentQuestionIdx + 1);
      }
    },
    [
      isLoading,
      awaitingLock,
      currentQuestionIdx,
      rawResponses,
      validatedDNA,
      addUserMessage,
      mapAnswerToDNA,
      addAgentMessage,
      presentQuestion,
    ]
  );

  // Handle sprint lock confirmation
  const handleLockConfirm = useCallback(
    async (confirmed: boolean) => {
      setAwaitingLock(false);

      if (!confirmed) {
        await addAgentMessage({
          content: `Sem problema. Vamos revisitar as últimas respostas.\n\nQual pergunta você quer responder novamente?`,
        });
        // Go back to first question of current sprint
        const sprintConfig = SPRINT_CONFIG.find((s) => s.sprint === lockSprint);
        if (sprintConfig) {
          const firstIdx = DIAGNOSTIC_QUESTIONS.findIndex(
            (q) => q.id === sprintConfig.questionIds[0]
          );
          setCurrentQuestionIdx(firstIdx);
          await presentQuestion(firstIdx);
        }
        return;
      }

      addUserMessage("✅ Sim, podemos travar.");
      setLockedSprints((prev) => [...prev, lockSprint!]);

      const nextIdx = currentQuestionIdx + 1;
      if (nextIdx >= DIAGNOSTIC_QUESTIONS.length) {
        await handleAllAnswered(rawResponses, validatedDNA);
      } else {
        const nextQ = DIAGNOSTIC_QUESTIONS[nextIdx];
        const nextSprint = nextQ.sprint;
        setCurrentQuestionIdx(nextIdx);
        await addAgentMessage({
          content: `🔒 Sprint ${lockSprint} travado com sucesso!\n\nAvançando para o **Sprint ${nextSprint}: ${SPRINT_LABELS[nextSprint - 1]}**. Vamos continuar!`,
        });
        await presentQuestion(nextIdx);
      }
    },
    [
      awaitingLock,
      lockSprint,
      currentQuestionIdx,
      rawResponses,
      validatedDNA,
      addAgentMessage,
      addUserMessage,
      presentQuestion,
    ]
  );

  // Handle all questions answered
  const handleAllAnswered = useCallback(
    async (responses: Record<string, string>, dna: ValidatedDNA) => {
      // Validate consistency
      const conflict = validateConsistency(dna);
      if (conflict) {
        await addAgentMessage({
          content: `⚠️ **Detectei uma inconsistência estratégica:**\n\n${conflict}\n\nVocê quer ajustar antes de finalizar?`,
        });
        return;
      }

      const output = generateDNAOutput(dna);
      const briefing = generateMasterBriefing(dna);

      // Save to localStorage (fallback if Supabase not configured)
      try {
        localStorage.setItem(
          "b2a_dna_output",
          JSON.stringify({ dna, output, briefing, completedAt: new Date().toISOString() })
        );

        // Try saving to Supabase via API
        await fetch("/api/dna/save", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            raw_responses: responses,
            validated_dna: dna,
            master_briefing: briefing,
            step_index: 4,
          }),
        });
      } catch (_) {
        // If Supabase not configured, localStorage is fine
      }

      await addAgentMessage({
        content: `🎯 **DIAGNÓSTICO COMPLETO!**\n\nExtrai o **DNA Completo** da B2A Engenharia com sucesso.\n\n✅ 4 Sprints concluídos\n✅ DNA validado e travado\n✅ Briefing master gerado\n✅ JSON de instrução para os agentes prontos\n\nRedirecionando para o painel de resultados...`,
      });

      setCompleted(true);
      setLockedSprints([1, 2, 3, 4]);

      setTimeout(() => {
        router.push("/dna");
      }, 2500);
    },
    [addAgentMessage, router]
  );

  // Handle free text input
  const handleSendText = useCallback(async () => {
    const text = inputValue.trim();
    if (!text || isLoading) return;
    setInputValue("");

    if (awaitingStart) {
      setAwaitingStart(false);
      addUserMessage(text);
      await presentQuestion(0);
      return;
    }

    if (awaitingLock) {
      const isYes = /sim|s|yes|y|ok|vamos|confirmo|pode/i.test(text);
      await handleLockConfirm(isYes);
      return;
    }

    // Free text answer to a question
    const question = DIAGNOSTIC_QUESTIONS[currentQuestionIdx];
    if (!question) return;

    addUserMessage(text);
    const newResponses = { ...rawResponses, [question.id]: `custom:${text}` };
    const newDNA = { ...validatedDNA };
    setRawResponses(newResponses);
    setValidatedDNA(newDNA);

    if (isLastQuestionOfSprint(question.id)) {
      setLockSprint(question.sprint);
      setAwaitingLock(true);
      await addAgentMessage({
        content: `Entendido! Registrei sua resposta personalizada.\n\nConcluímos todas as questões do **Sprint ${question.sprint}: ${SPRINT_LABELS[question.sprint - 1]}**.\n\n⚠️ Podemos **travar esta parte da estratégia** para a B2A Engenharia?`,
        isLockPrompt: true,
      });
    } else if (isLastQuestion(question.id)) {
      await handleAllAnswered(newResponses, newDNA);
    } else {
      setCurrentQuestionIdx((prev) => prev + 1);
      await presentQuestion(currentQuestionIdx + 1);
    }
  }, [
    inputValue,
    isLoading,
    awaitingStart,
    awaitingLock,
    currentQuestionIdx,
    rawResponses,
    validatedDNA,
    addUserMessage,
    presentQuestion,
    handleLockConfirm,
    handleAllAnswered,
    addAgentMessage,
  ]);

  // Keyboard handler
  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault();
      handleSendText();
    }
  };

  // Start button
  const handleStart = async () => {
    setAwaitingStart(false);
    addUserMessage("Estou pronto! Vamos começar.");
    await presentQuestion(0);
  };

  // Get sprint number for a message's question
  const getSprintNum = (questionId?: string) => {
    if (!questionId) return null;
    const q = DIAGNOSTIC_QUESTIONS.find((q) => q.id === questionId);
    return q?.sprint ?? null;
  };

  return (
    <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column" }}>
      {/* NAVBAR */}
      <nav className="navbar">
        <div className="navbar-logo">
          <Link href="/" style={{ display: "flex", alignItems: "center", gap: "10px", textDecoration: "none" }}>
            <div className="navbar-logo-icon">B²</div>
            <span className="navbar-logo-text">B2A <span>Estratégia</span></span>
          </Link>
        </div>
        <span className="navbar-badge">
          {completed ? "✅ DNA Travado" : `Sprint ${activeSprint} / 4`}
        </span>
      </nav>

      {/* SPRINT PROGRESS */}
      <div className="sprint-progress container">
        <div className="progress-steps">
          {SPRINT_CONFIG.map((s) => {
            const isLocked = lockedSprints.includes(s.sprint);
            const isActive = activeSprint === s.sprint && !isLocked;
            return (
              <div
                key={s.sprint}
                className={`progress-step ${isLocked || completed ? "completed" : ""} ${isActive ? "active" : ""}`}
              >
                <div className="progress-step-circle">
                  {isLocked || completed ? "✓" : s.sprint}
                </div>
                <span className="progress-step-label">{s.label}</span>
              </div>
            );
          })}
        </div>
      </div>

      {/* CHAT MESSAGES */}
      <div
        className="chat-container"
        style={{ flex: 1 }}
        role="log"
        aria-label="Conversa com o Agente Estrategista"
        aria-live="polite"
      >
        <div className="chat-messages">
          {messages.map((msg) => {
            if (msg.role === "user") {
              return (
                <div key={msg.id} className="msg-user">
                  <div className="msg-user-bubble">{msg.content}</div>
                </div>
              );
            }

            const sprintNum = getSprintNum(msg.questionId);

            return (
              <div key={msg.id} className="msg-agent">
                <div className="msg-agent-avatar" aria-hidden="true">🧠</div>
                <div style={{ maxWidth: "82%", display: "flex", flexDirection: "column", gap: "0" }}>
                  {/* Sprint badge */}
                  {sprintNum && (
                    <span className={`sprint-badge sprint-badge-${sprintNum}`} style={{ display: "inline-flex", width: "fit-content" }}>
                      Sprint {sprintNum} — {SPRINT_LABELS[sprintNum - 1]}
                    </span>
                  )}

                  {/* Bubble */}
                  <div className="msg-agent-bubble">
                    <FormattedText text={msg.content} />
                  </div>

                  {/* Choice cards */}
                  {msg.choices && !awaitingLock && (
                    <div className="choices-container">
                      {msg.choices.map((choice) => (
                        <button
                          key={choice.letter}
                          className="choice-card"
                          onClick={() => handleChoiceSelect(choice)}
                          disabled={isLoading}
                          aria-label={`Opção ${choice.letter}: ${choice.title}`}
                        >
                          <div className="choice-card-letter">{choice.letter}</div>
                          <div className="choice-card-content">
                            <div className="choice-card-title">{choice.title}</div>
                            <div className="choice-card-desc">{choice.description}</div>
                          </div>
                        </button>
                      ))}
                    </div>
                  )}

                  {/* Why box */}
                  {msg.whyText && (
                    <div className="why-box">
                      <span className="why-icon">💡</span>
                      <p className="why-text">
                        <FormattedText text={msg.whyText} />
                      </p>
                    </div>
                  )}

                  {/* Lock confirm buttons */}
                  {msg.isLockPrompt && awaitingLock && lockSprint === getSprintNum(msg.questionId) && (
                    <div className="lock-confirm" style={{ marginTop: "16px" }}>
                      <button
                        className="btn btn-success"
                        onClick={() => handleLockConfirm(true)}
                        id={`btn-lock-confirm-sprint-${lockSprint}`}
                        aria-label={`Confirmar travamento do Sprint ${lockSprint}`}
                      >
                        🔒 Sim, travar Sprint {lockSprint}
                      </button>
                      <button
                        className="btn btn-ghost"
                        onClick={() => handleLockConfirm(false)}
                        id={`btn-lock-reject-sprint-${lockSprint}`}
                        aria-label={`Revisar Sprint ${lockSprint}`}
                      >
                        ↩️ Revisar respostas
                      </button>
                    </div>
                  )}
                </div>
              </div>
            );
          })}

          {/* Loading indicator */}
          {isLoading && (
            <div className="msg-agent">
              <div className="msg-agent-avatar" aria-hidden="true">🧠</div>
              <div className="msg-agent-bubble" aria-label="Agente digitando...">
                <div className="loading-dots">
                  <span /><span /><span />
                </div>
              </div>
            </div>
          )}

          <div ref={messagesEndRef} />
        </div>
      </div>

      {/* ACTION BAR */}
      <div className="action-bar" role="form" aria-label="Enviar resposta">
        <div className="action-bar-inner">
          {awaitingStart ? (
            <button
              className="btn btn-primary btn-full btn-lg"
              onClick={handleStart}
              id="btn-start-diagnostic"
              aria-label="Iniciar diagnóstico estratégico"
            >
              🚀 Iniciar o Diagnóstico Estratégico
            </button>
          ) : (
            <>
              <input
                ref={inputRef}
                className="action-bar-input"
                type="text"
                placeholder={
                  awaitingLock
                    ? "Digite 'Sim' para travar ou 'Não' para revisar..."
                    : "Ou escreva sua própria resposta..."
                }
                value={inputValue}
                onChange={(e) => setInputValue(e.target.value)}
                onKeyDown={handleKeyDown}
                disabled={isLoading || completed}
                id="input-user-response"
                aria-label="Campo de resposta"
              />
              <button
                className="btn btn-primary"
                onClick={handleSendText}
                disabled={isLoading || !inputValue.trim() || completed}
                id="btn-send-response"
                aria-label="Enviar resposta"
              >
                ↑
              </button>
            </>
          )}
        </div>
      </div>
    </div>
  );
}

// ─── Inline markdown-lite renderer ─────────────────────────
function FormattedText({ text }: { text: string }) {
  const lines = text.split("\n");
  return (
    <>
      {lines.map((line, i) => {
        // Bold
        const parts = line.split(/\*\*(.*?)\*\*/g);
        return (
          <p
            key={i}
            style={{
              margin: i === lines.length - 1 ? 0 : "0 0 8px 0",
              lineHeight: 1.65,
            }}
          >
            {parts.map((part, j) =>
              j % 2 === 1 ? <strong key={j}>{part}</strong> : part
            )}
          </p>
        );
      })}
    </>
  );
}
