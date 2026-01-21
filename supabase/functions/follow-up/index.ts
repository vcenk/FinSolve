// Supabase Edge Function for follow-up questions in AI Tutor mode

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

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

async function callDeepSeek(
  messages: { role: string; content: string }[]
): Promise<string> {
  const apiKey = Deno.env.get("DEEPSEEK_API_KEY");
  if (!apiKey) throw new Error("DEEPSEEK_API_KEY not configured");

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

serve(async (req) => {
  // Handle CORS
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const {
      problem_id,
      question,
      conversation_history = [],
      problem_context,
    }: FollowUpRequest = await req.json();

    // Validate input
    if (!question) {
      return new Response(
        JSON.stringify({ error: "Question is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Build message history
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

    // Get response from DeepSeek (cheaper for follow-ups)
    const response = await callDeepSeek(messages);

    return new Response(
      JSON.stringify({
        answer: response,
        model: "deepseek",
        cost: 0.001,
      }),
      {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    console.error("Error in follow-up:", error);
    return new Response(
      JSON.stringify({ error: error.message || "Failed to process follow-up" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
