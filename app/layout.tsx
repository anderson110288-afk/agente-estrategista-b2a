import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Agente Estrategista B2A | Sistema arOS",
  description: "O cérebro de marketing da B2A Engenharia. Extraia o DNA do seu negócio com o Agente Estrategista e nunca mais escreva prompts manuais.",
  keywords: "B2A Engenharia, regularização de obras, marketing estratégico, agente IA, DNA de marca",
  authors: [{ name: "B2A Engenharia" }],
  openGraph: {
    title: "Agente Estrategista B2A",
    description: "Sistema arOS — Zero Prompt™. Extraia o DNA do seu negócio.",
    type: "website",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="pt-BR">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
      </head>
      <body>
        <div className="bg-gradient-animated" aria-hidden="true" />
        <div className="page-wrapper">
          {children}
        </div>
      </body>
    </html>
  );
}
