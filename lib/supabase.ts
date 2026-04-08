import { createClient } from "@supabase/supabase-js";
import { BrandDNA } from "./types";

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!;
const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;

export const supabase = createClient(supabaseUrl, supabaseKey);

// ── Brand DNA CRUD ──────────────────────────────────────────
export async function saveDNA(data: Omit<BrandDNA, "id" | "created_at" | "updated_at">) {
  const { data: result, error } = await supabase
    .from("brand_dna")
    .upsert(
      {
        ...data,
        updated_at: new Date().toISOString(),
      },
      { onConflict: "user_id" }
    )
    .select()
    .single();

  if (error) throw error;
  return result as BrandDNA;
}

export async function loadDNA(userId: string): Promise<BrandDNA | null> {
  const { data, error } = await supabase
    .from("brand_dna")
    .select("*")
    .eq("user_id", userId)
    .order("updated_at", { ascending: false })
    .limit(1)
    .single();

  if (error && error.code !== "PGRST116") throw error;
  return data as BrandDNA | null;
}

export async function createAnonymousDNA(): Promise<BrandDNA> {
  const anonId = `anon_${Date.now()}_${Math.random().toString(36).slice(2)}`;

  const { data, error } = await supabase
    .from("brand_dna")
    .insert({
      user_id: anonId,
      step_index: 0,
      raw_responses: {},
      validated_dna: {},
      master_briefing: "",
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) throw error;
  return data as BrandDNA;
}
