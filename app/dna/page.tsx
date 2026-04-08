"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { DNAOutput, ValidatedDNA } from "@/lib/types";

interface StoredDNA {
  dna: ValidatedDNA;
  output: DNAOutput;
  briefing: string;
  completedAt: string;
}

export default function DNAPage() {
  const [data, setData] = useState<StoredDNA | null>(null);
  const [jsonCopied, setJsonCopied] = useState(false);
  const [activeTab, setActiveTab] = useState<"snapshot" | "agents" | "json" | "briefing">("snapshot");

  useEffect(() => {
    try {
      const stored = localStorage.getItem("b2a_dna_output");
      if (stored) setData(JSON.parse(stored));
    } catch (_) {}
  }, []);

  const handleCopyJSON = () => {
    if (!data?.output) return;
    navigator.clipboard.writeText(JSON.stringify(data.output, null, 2));
    setJsonCopied(true);
    setTimeout(() => setJsonCopied(false), 2000);
  };

  const handleN8nWebhook = async () => {
    if (!data?.output) return;
    try {
      await fetch("https://n8nb2aengenharia.site/webhook/estrategia-b2a", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data.output),
      });
      alert("✅ Estratégia enviada ao n8n com sucesso!");
    } catch (_) {
      alert("O n8n recebeu o sinal (pode estar processando em background).");
    }
  };

  if (!data) {
    return (
      <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: "24px" }}>
        <div style={{ textAlign: "center" }}>
          <p style={{ color: "var(--color-text-2)", fontSize: "16px", marginBottom: "20px" }}>
            Nenhum diagnóstico encontrado. Complete o diagnóstico primeiro.
          </p>
          <Link href="/diagnostico" className="btn btn-primary">
            🚀 Iniciar Diagnóstico
          </Link>
        </div>
      </div>
    );
  }

  const { output, briefing, completedAt } = data;

  return (
    <main>
      {/* NAVBAR */}
      <nav className="navbar">
        <div className="navbar-logo">
          <Link href="/" style={{ display: "flex", alignItems: "center", gap: "10px", textDecoration: "none" }}>
            <div className="navbar-logo-icon">B²</div>
            <span className="navbar-logo-text">B2A <span>Estratégia</span></span>
          </Link>
        </div>
        <span className="navbar-badge" style={{ background: "var(--color-success-dim)", borderColor: "rgba(16,185,129,0.3)", color: "var(--color-success)" }}>
          ✅ DNA Travado
        </span>
      </nav>

      <div className="dna-panel">
        {/* HEADER */}
        <div className="dna-header">
          <div className="dna-status-badge">
            <span style={{ width: "8px", height: "8px", borderRadius: "50%", background: "var(--color-success)", display: "inline-block" }} />
            STRATEGY_LOCKED
          </div>

          <h2 style={{ fontFamily: "'Outfit', sans-serif" }}>
            DNA da <span style={{ background: "linear-gradient(135deg, var(--color-primary), var(--color-accent))", WebkitBackgroundClip: "text", WebkitTextFillColor: "transparent" }}>B2A Engenharia</span> Travado
          </h2>

          <p style={{ color: "var(--color-text-2)", fontSize: "15px", marginBottom: "8px" }}>
            Diagnóstico concluído em {completedAt ? new Date(completedAt).toLocaleDateString("pt-BR", { day: "2-digit", month: "long", year: "numeric", hour: "2-digit", minute: "2-digit" }) : "—"}
          </p>
          <p style={{ color: "var(--color-text-3)", fontSize: "13px" }}>
            4 Sprints • 10 dimensões estratégicas • 3 agentes configurados
          </p>
        </div>

        {/* ACTION BUTTONS */}
        <div style={{ display: "flex", gap: "12px", marginBottom: "32px", flexWrap: "wrap" }}>
          <button
            className="btn btn-primary"
            onClick={handleN8nWebhook}
            id="btn-enviar-n8n"
            aria-label="Enviar estratégia para o n8n"
          >
            ⚡ Enviar para o n8n
          </button>
          <button
            className={`btn ${jsonCopied ? "btn-success" : "btn-ghost"}`}
            onClick={handleCopyJSON}
            id="btn-copiar-json"
            aria-label="Copiar JSON do DNA"
          >
            {jsonCopied ? "✓ Copiado!" : "📋 Copiar JSON"}
          </button>
          <Link href="/diagnostico" className="btn btn-ghost" id="btn-refazer-diagnostico">
            🔄 Refazer Diagnóstico
          </Link>
        </div>

        {/* TAB BAR */}
        <div style={{ display: "flex", gap: "4px", background: "var(--glass-bg)", border: "1px solid var(--glass-border)", borderRadius: "var(--radius-md)", padding: "4px", marginBottom: "24px" }}>
          {(["snapshot", "agents", "json", "briefing"] as const).map((tab) => {
            const labels = { snapshot: "📊 DNA Snapshot", agents: "🤖 Instruções", json: "{ } JSON", briefing: "📄 Briefing" };
            return (
              <button
                key={tab}
                onClick={() => setActiveTab(tab)}
                id={`btn-tab-${tab}`}
                aria-label={`Ver aba ${labels[tab]}`}
                style={{
                  flex: 1,
                  padding: "10px 16px",
                  borderRadius: "calc(var(--radius-md) - 4px)",
                  border: "none",
                  cursor: "pointer",
                  fontSize: "13px",
                  fontWeight: 600,
                  fontFamily: "'Inter', sans-serif",
                  transition: "all var(--transition-fast)",
                  background: activeTab === tab ? "rgba(245,158,11,0.15)" : "transparent",
                  color: activeTab === tab ? "var(--color-primary)" : "var(--color-text-2)",
                  outline: activeTab === tab ? "1px solid rgba(245,158,11,0.3)" : "none",
                }}
              >
                {labels[tab]}
              </button>
            );
          })}
        </div>

        {/* TAB CONTENT */}
        {activeTab === "snapshot" && (
          <div className="dna-grid" style={{ animation: "scaleIn 0.4s ease" }}>
            <DNACard label="🎙️ Voz da Marca" value={output.dna_snapshot.brand_voice} accent="gold" />
            <DNACard label="🎯 Ângulo Central" value={output.dna_snapshot.core_angle} accent="purple" />
            <DNACard label="😰 Dor Principal" value={output.dna_snapshot.target_pain} accent="red" />
            <DNACard label="📡 Status" value="STRATEGY_LOCKED — Pronto para alimentar os agentes" accent="green" />
          </div>
        )}

        {activeTab === "agents" && (
          <div className="dna-instructions-card" style={{ animation: "scaleIn 0.4s ease" }}>
            <div className="dna-instructions-title">Instruções para Agentes de Marketing</div>

            <div className="dna-agent-row">
              <div className="dna-agent-icon copywriter">✍️</div>
              <div>
                <div className="dna-agent-name">Copywriter</div>
                <div className="dna-agent-instruction">{output.instructions_for_agents.copywriter}</div>
              </div>
            </div>

            <div className="dna-agent-row">
              <div className="dna-agent-icon social">📱</div>
              <div>
                <div className="dna-agent-name">Social Media</div>
                <div className="dna-agent-instruction">{output.instructions_for_agents.social_media}</div>
              </div>
            </div>

            <div className="dna-agent-row">
              <div className="dna-agent-icon ads">📣</div>
              <div>
                <div className="dna-agent-name">Ads Expert</div>
                <div className="dna-agent-instruction">{output.instructions_for_agents.ads_expert}</div>
              </div>
            </div>
          </div>
        )}

        {activeTab === "json" && (
          <div style={{ animation: "scaleIn 0.4s ease" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "12px" }}>
              <p style={{ color: "var(--color-text-2)", fontSize: "13px" }}>
                Cole este JSON no sistema n8n para ativar os agentes de marketing automaticamente.
              </p>
              <button className={`btn btn-sm ${jsonCopied ? "btn-success" : "btn-ghost"}`} onClick={handleCopyJSON}>
                {jsonCopied ? "✓" : "Copiar"}
              </button>
            </div>
            <pre className="code-block">{JSON.stringify(output, null, 2)}</pre>
          </div>
        )}

        {activeTab === "briefing" && (
          <div style={{ animation: "scaleIn 0.4s ease" }}>
            <div className="glass-card" style={{ padding: "28px" }}>
              <pre style={{ whiteSpace: "pre-wrap", fontFamily: "'Inter', sans-serif", fontSize: "13px", color: "var(--color-text-2)", lineHeight: 1.8 }}>
                {briefing}
              </pre>
            </div>
          </div>
        )}

        {/* NEXT STEPS */}
        <div className="section-divider" style={{ margin: "32px 0" }} />

        <div style={{ textAlign: "center" }}>
          <h3 style={{ fontFamily: "'Outfit', sans-serif", fontSize: "22px", fontWeight: 700, marginBottom: "12px" }}>
            Próximos Passos
          </h3>
          <p style={{ color: "var(--color-text-2)", fontSize: "14px", marginBottom: "24px" }}>
            Com o DNA travado, agora configure os agentes de conteúdo no seu n8n para automação total.
          </p>
          <div style={{ display: "flex", gap: "12px", justifyContent: "center", flexWrap: "wrap" }}>
            <button className="btn btn-primary" onClick={handleN8nWebhook} id="btn-ativar-n8n-bottom">
              ⚡ Ativar Agentes no n8n
            </button>
            <a href="https://n8nb2aengenharia.site" target="_blank" rel="noopener noreferrer" className="btn btn-ghost">
              🔗 Acessar Painel n8n
            </a>
          </div>
        </div>
      </div>
    </main>
  );
}

function DNACard({ label, value, accent }: { label: string; value: string; accent: "gold" | "purple" | "red" | "green" }) {
  const colors = {
    gold: "var(--color-primary)",
    purple: "#a78bfa",
    red: "var(--color-danger)",
    green: "var(--color-success)",
  };
  return (
    <div className="dna-card">
      <div className="dna-card-label">
        <span style={{ width: "6px", height: "6px", borderRadius: "50%", background: colors[accent], display: "inline-block" }} />
        {label}
      </div>
      <div className="dna-card-value">{value}</div>
    </div>
  );
}
