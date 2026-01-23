// Supabase Edge Function for follow-up questions in AI Tutor mode

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// Security constants
const MAX_QUESTION_LENGTH = 2000;
const MAX_CONTEXT_LENGTH = 10000;

// Follow-up limits per tier
const TIER_FOLLOWUP_LIMITS: Record<string, number> = {
  free: 2,
  starter: 5,
  pro: -1, // unlimited
  unlimited: -1, // unlimited
};

// CORS headers for Supabase Edge Functions
// Note: Mobile apps don't use CORS (browser-only), but Supabase client may send preflight
// JWT verification is the primary security mechanism for mobile apps
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// Security headers for all responses
function getSecurityHeaders(): Record<string, string> {
  return {
    ...corsHeaders,
    "Content-Type": "application/json",
    "X-Content-Type-Options": "nosniff",
    "Cache-Control": "no-store, no-cache, must-revalidate",
  };
}

const FOLLOWUP_SYSTEM_PROMPT = `You are an AI tutor helping a student understand a financial problem they just solved.

Guidelines:
- Build on the solution context provided
- Explain concepts clearly and intuitively
- Use analogies and examples when helpful
- Keep responses focused and educational
- Encourage deep understanding

Always maintain an encouraging, educational tone.`;

interface FollowUpRequest {
  problem_id: string;
  question: string;
  conversation_history?: { role: string; content: string }[];
  problem_context?: {
    problem_text: string;
    solution: string;
    problem_type: string;
  };
}

// Call OpenAI API (used as fallback)
async function callOpenAI(
  messages: { role: string; content: string }[]
): Promise<string> {
  const apiKey = Deno.env.get("OPENAI_API_KEY");
  if (!apiKey) throw new Error("OPENAI_API_KEY not configured");

  const response = await fetch("https://api.openai.com/v1/chat/completions", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model: "gpt-4o-mini",
      messages: [
        { role: "system", content: FOLLOWUP_SYSTEM_PROMPT },
        ...messages,
      ],
      temperature: 0.3,
      max_tokens: 1500,
    }),
  });

  if (!response.ok) {
    throw new Error(`OpenAI API error: ${response.status}`);
  }

  const data = await response.json();
  return data.choices[0].message.content;
}

// Call DeepSeek API (falls back to OpenAI if not configured)
async function callDeepSeek(
  messages: { role: string; content: string }[]
): Promise<string> {
  const apiKey = Deno.env.get("DEEPSEEK_API_KEY");
  if (!apiKey) {
    // Fallback to OpenAI
    return callOpenAI(messages);
  }

  const response = await fetch("https://api.deepseek.com/v1/chat/completions", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model: "deepseek-chat",
      messages: [
        { role: "system", content: FOLLOWUP_SYSTEM_PROMPT },
        ...messages,
      ],
      temperature: 0.3,
      max_tokens: 1500,
    }),
  });

  if (!response.ok) {
    throw new Error(`DeepSeek API error: ${response.status}`);
  }

  const data = await response.json();
  return data.choices[0].message.content;
}

// Verify JWT and check follow-up quota
async function verifyUserAndCheckFollowUpQuota(
  authHeader: string | null,
  problemId: string
): Promise<{ userId: string; canFollowUp: boolean; error?: string }> {
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return { userId: "", canFollowUp: false, error: "Missing or invalid authorization header" };
  }

  const token = authHeader.replace("Bearer ", "");

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !supabaseServiceKey) {
    return { userId: "", canFollowUp: false, error: "Server configuration error" };
  }

  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  // Verify JWT token
  const { data: userData, error: authError } = await supabase.auth.getUser(token);

  if (authError || !userData.user) {
    return { userId: "", canFollowUp: false, error: "Invalid or expired token" };
  }

  const userId = userData.user.id;

  // Get user's subscription tier
  const { data: profile } = await supabase
    .from("profiles")
    .select("subscription_tier")
    .eq("id", userId)
    .single();

  const tier = profile?.subscription_tier || "free";
  const followUpLimit = TIER_FOLLOWUP_LIMITS[tier] || TIER_FOLLOWUP_LIMITS.free;

  // Unlimited follow-ups for pro/unlimited tiers
  if (followUpLimit === -1) {
    return { userId, canFollowUp: true };
  }

  // Check conversation count for this problem
  const { data: conversation } = await supabase
    .from("conversations")
    .select("message_count")
    .eq("problem_id", problemId)
    .eq("user_id", userId)
    .single();

  const messageCount = conversation?.message_count || 0;

  if (messageCount >= followUpLimit) {
    return {
      userId,
      canFollowUp: false,
      error: `Follow-up limit reached (${followUpLimit} for ${tier} tier)`,
    };
  }

  return { userId, canFollowUp: true };
}

serve(async (req) => {
  const securityHeaders = getSecurityHeaders();

  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // 1. Parse request first to get problem_id for quota check
    const {
      problem_id,
      question,
      conversation_history = [],
      problem_context,
    }: FollowUpRequest = await req.json();

    // 2. Verify JWT and check follow-up quota
    const authHeader = req.headers.get("authorization");
    const { userId, canFollowUp, error: authError } = await verifyUserAndCheckFollowUpQuota(
      authHeader,
      problem_id
    );

    if (!canFollowUp) {
      return new Response(
        JSON.stringify({ error: authError || "Unauthorized" }),
        {
          status: authError?.includes("limit") ? 429 : 401,
          headers: securityHeaders,
        }
      );
    }

    // 3. Validate input
    if (!question) {
      return new Response(
        JSON.stringify({ error: "Question is required" }),
        { status: 400, headers: securityHeaders }
      );
    }

    // Validate question length
    if (question.length > MAX_QUESTION_LENGTH) {
      return new Response(
        JSON.stringify({ error: `Question exceeds maximum length of ${MAX_QUESTION_LENGTH} characters` }),
        { status: 400, headers: securityHeaders }
      );
    }

    // Validate context length
    if (problem_context) {
      const contextLength =
        (problem_context.problem_text?.length || 0) +
        (problem_context.solution?.length || 0);
      if (contextLength > MAX_CONTEXT_LENGTH) {
        return new Response(
          JSON.stringify({ error: "Problem context exceeds maximum size" }),
          { status: 400, headers: securityHeaders }
        );
      }
    }

    // 4. Build message history
    const messages: { role: string; content: string }[] = [];

    // Add problem context if available
    if (problem_context) {
      messages.push({
        role: "user",
        content: `Problem Context:
Problem: ${problem_context.problem_text}
Type: ${problem_context.problem_type}
Solution: ${problem_context.solution}

The student has worked through this problem and now has follow-up questions.`,
      });
      messages.push({
        role: "assistant",
        content: "I understand you've worked through this problem. I'm here to help you understand it better. What would you like to know?",
      });
    }

    // Add conversation history
    for (const msg of conversation_history) {
      messages.push(msg);
    }

    // Add current question
    messages.push({
      role: "user",
      content: question,
    });

    // 5. Get response (DeepSeek or OpenAI fallback)
    const hasDeepSeek = !!Deno.env.get("DEEPSEEK_API_KEY");
    const response = await callDeepSeek(messages);

    return new Response(
      JSON.stringify({
        answer: response,
        model: hasDeepSeek ? "deepseek" : "gpt4o-mini",
        cost: hasDeepSeek ? 0.001 : 0.002,
      }),
      { headers: securityHeaders }
    );
  } catch (error) {
    console.error("Error in follow-up:", error);
    return new Response(
      JSON.stringify({ error: error.message || "Failed to process follow-up" }),
      { status: 500, headers: securityHeaders }
    );
  }
});
