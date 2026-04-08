import { NextRequest, NextResponse } from "next/server";
import { createClient } from "@supabase/supabase-js";

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const { raw_responses, validated_dna, master_briefing, step_index } = body;

    const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
    const supabaseKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

    // If Supabase not configured, return OK (frontend stored locally)
    if (!supabaseUrl || !supabaseKey) {
      return NextResponse.json({
        success: true,
        message: "Supabase not configured — data stored locally",
        local: true,
      });
    }

    const supabase = createClient(supabaseUrl, supabaseKey);

    // Use a session user_id if available, else anonymous
    const user_id = `anon_${Date.now()}`;

    const { data, error } = await supabase
      .from("brand_dna")
      .upsert(
        {
          user_id,
          step_index: step_index ?? 4,
          raw_responses,
          validated_dna,
          master_briefing,
          updated_at: new Date().toISOString(),
        },
        { onConflict: "user_id" }
      )
      .select()
      .single();

    if (error) {
      console.error("Supabase error:", error);
      return NextResponse.json({ success: false, error: error.message }, { status: 500 });
    }

    return NextResponse.json({ success: true, data });
  } catch (err) {
    console.error("API error:", err);
    return NextResponse.json({ success: false, error: "Internal server error" }, { status: 500 });
  }
}
