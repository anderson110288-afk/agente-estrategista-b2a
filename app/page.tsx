import Link from "next/link";

export default function HomePage() {
  return (
    <main>
      {/* NAVBAR */}
      <nav className="navbar">
        <div className="navbar-logo">
          <div className="navbar-logo-icon">B²</div>
          <span className="navbar-logo-text">B2A <span>Estratégia</span></span>
        </div>
        <span className="navbar-badge">Sistema arOS</span>
      </nav>

      {/* HERO */}
      <section className="hero container">
        <div className="hero-chip">
          <span className="hero-chip-dot" />
          Zero Prompt™ — Agente Nível 0
        </div>

        <h1>
          O Cérebro de Marketing<br />
          da <span className="gradient-text">B2A Engenharia</span>
        </h1>

        <p className="hero-subtitle">
          O Agente Estrategista extrai o DNA completo do seu negócio através de 4 Sprints de Descoberta.
          Você nunca mais precisará escrever um prompt manual.
        </p>

        <div className="hero-cta-group">
          <Link href="/diagnostico" className="btn btn-primary btn-lg">
            🚀 Iniciar Diagnóstico
          </Link>
          <a href="#como-funciona" className="btn btn-ghost btn-lg">
            Como funciona
          </a>
        </div>
      </section>

      <div className="section-divider" />

      {/* FEATURES */}
      <section id="como-funciona" className="container">
        <div style={{ textAlign: "center", marginBottom: "40px" }}>
          <h2 style={{
            fontFamily: "'Outfit', sans-serif",
            fontSize: "clamp(26px, 4vw, 38px)",
            fontWeight: 800,
            lineHeight: 1.2,
            marginBottom: "12px"
          }}>
            4 Sprints. 1 Estratégia.<br />
            <span style={{ color: "var(--color-primary)" }}>Resultado garantido.</span>
          </h2>
          <p style={{ color: "var(--color-text-2)", fontSize: "16px" }}>
            O agente conduz você como um gerente — sem respostas vagas, sem tempo perdido.
          </p>
        </div>

        <div className="features-grid">
          <div className="feature-card">
            <div className="feature-icon">🧬</div>
            <h3 className="feature-title">Sprint 1 — Identidade Profunda</h3>
            <p className="feature-desc">
              Define o nicho (Regularização/Obra), o Inimigo Comum e o Mecanismo Único que diferencia a B2A de qualquer concorrente.
            </p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">🎯</div>
            <h3 className="feature-title">Sprint 2 — Avatar & Psicologia</h3>
            <p className="feature-desc">
              Mapeia os medos reais (multas, embargos) e os desejos profundos (valorização patrimonial) do seu cliente ideal.
            </p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">💡</div>
            <h3 className="feature-title">Sprint 3 — Engenharia de Oferta</h3>
            <p className="feature-desc">
              Desenvolve ângulos de venda irresistíveis: Preço de Custo e Agilidade Jurídica como diferenciais de conversão.
            </p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">📡</div>
            <h3 className="feature-title">Sprint 4 — Plano de Canais</h3>
            <p className="feature-desc">
              Define onde e como falar com seu avatar. Gera instruções automáticas para Copywriter, Social Media e Ads Expert.
            </p>
          </div>
        </div>
      </section>

      <div className="section-divider" />

      {/* OUTPUT PREVIEW */}
      <section className="container" style={{ paddingBottom: "80px" }}>
        <div style={{ textAlign: "center", marginBottom: "32px" }}>
          <h2 style={{
            fontFamily: "'Outfit', sans-serif",
            fontSize: "clamp(22px, 3.5vw, 32px)",
            fontWeight: 800,
            marginBottom: "8px"
          }}>
            Saída para o <span style={{ color: "var(--color-accent)" }}>n8n</span>
          </h2>
          <p style={{ color: "var(--color-text-2)", fontSize: "15px" }}>
            Ao final, o agente gera um JSON travado que alimenta todos os seus agentes de conteúdo automaticamente.
          </p>
        </div>

        <div className="glass-card" style={{ padding: "28px" }}>
          <div style={{
            display: "flex",
            alignItems: "center",
            gap: "8px",
            marginBottom: "16px"
          }}>
            <div style={{ width: "12px", height: "12px", borderRadius: "50%", background: "#ef4444" }} />
            <div style={{ width: "12px", height: "12px", borderRadius: "50%", background: "#f59e0b" }} />
            <div style={{ width: "12px", height: "12px", borderRadius: "50%", background: "#10b981" }} />
            <span style={{ marginLeft: "8px", fontSize: "12px", color: "var(--color-text-3)" }}>
              brand_dna_output.json
            </span>
          </div>
          <pre className="code-block" style={{ margin: 0 }}>{`{
  "system_status": "STRATEGY_LOCKED",
  "dna_snapshot": {
    "brand_voice": "Autoridade Técnica, Pragmática e Confiável",
    "core_angle": "Regularização sem burocracia para o proprietário",
    "target_pain": "Insegurança jurídica e risco de perda de patrimônio"
  },
  "instructions_for_agents": {
    "copywriter": "Basear todos os ganchos na Tabela de Preço de Custo e
    nas leis de zoneamento locais.",
    "social_media": "Focar em posts de 'Antes e Depois' da regularização.",
    "ads_expert": "Público: Investidores imobiliários e proprietários
    em bairros irregulares."
  }
}`}</pre>
        </div>

        <div style={{ textAlign: "center", marginTop: "40px" }}>
          <Link href="/diagnostico" className="btn btn-primary btn-lg">
            ⚡ Começar Agora — É Gratuito
          </Link>
        </div>
      </section>
    </main>
  );
}
