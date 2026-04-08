import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Permite chamadas para o Supabase e n8n sem CORS bloqueado em server-side
  async headers() {
    return [
      {
        source: "/api/:path*",
        headers: [
          { key: "Access-Control-Allow-Origin", value: "*" },
          { key: "Access-Control-Allow-Methods", value: "GET, POST, PUT, DELETE, OPTIONS" },
          { key: "Access-Control-Allow-Headers", value: "Content-Type, Authorization" },
        ],
      },
    ];
  },
  // Logging para debugging
  logging: {
    fetches: { fullUrl: true },
  },
};

export default nextConfig;
