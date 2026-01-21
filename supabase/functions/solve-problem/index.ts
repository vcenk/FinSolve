// Supabase Edge Function for solving financial problems
// Uses smart routing to select optimal AI model

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// CORS headers
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

// System prompt for financial problem solving
const FINANCE_SYSTEM_PROMPT = `You are an expert CFA/CPA exam tutor. When solving financial problems:

1. First, identify the problem type and relevant formulas
2. List all given information clearly
3. Show step-by-step calculations with explanations
4. Present the final answer with proper units
5. Add a brief explanation of the underlying concept

Format your response as JSON:
{
  "problem_type": "TVM|FIXED_INCOME|DERIVATIVES|EQUITY|PORTFOLIO|RATIOS|ACCOUNTING|TAX|ETHICS",
  "given": [{"name": "value_name", "value": "value", "unit": "unit"}],
  "formula": "Main formula used",
  "steps": [
    {"step_number": 1, "title": "Step title", "content": "Description", "calculation": "math expression"}
  ],
  "answer": "Final answer with units",
  "concept": "Brief explanation of the underlying concept"
}

Use proper financial notation and be precise with calculations.`;

interface SolveRequest {
  text?: string;
  image_base64?: string;
  model?: string;
  user_id?: string;
}

interface RouteDecision {
  model: "deepseek" | "gemini" | "gpt4o" | "claude";
  reason: string;
  estimatedCost: number;
}

// Pattern matchers for problem classification
const FORMULA_PATTERNS = {
  TVM: /\b(PV|FV|NPV|IRR|PMT|present value|future value|annuity)\b/i,
  BOND: /\b(bond price|YTM|yield to maturity|duration|convexity|coupon)\b/i,
  RATIO: /\b(ROE|ROA|current ratio|quick ratio|debt.to.equity|DuPont)\b/i,
  CAPM: /\b(CAPM|beta|expected return|risk.free|market premium)\b/i,
  OPTIONS: /\b(black.scholes|call option|put option|delta|gamma)\b/i,
  ETHICS: /\b(ethics|violation|standard|professional conduct|fiduciary)\b/i,
};

// Route problem to appropriate model
function routeProblem(text: string, hasImage: boolean): RouteDecision {
  // Image processing required
  if (hasImage) {
    return {
      model: "gemini",
      reason: "Image input requires vision model",
      estimatedCost: 0.003,
    };
  }

  // Ethics questions
  if (FORMULA_PATTERNS.ETHICS.test(text)) {
    return {
      model: "claude",
      reason: "Ethics question benefits from nuanced reasoning",
      estimatedCost: 0.002,
    };
  }

  // Complex problems (long text or multiple parts)
  const wordCount = text.split(/\s+/).length;
  const hasComplexIndicators = /scenario|case study|analyst report|multi.step/i.test(text);

  if (wordCount > 150 || hasComplexIndicators) {
    return {
      model: "gpt4o",
      reason: "Complex multi-step problem",
      estimatedCost: 0.015,
    };
  }

  // Default to DeepSeek for standard problems
  return {
    model: "deepseek",
    reason: "Standard calculation problem",
    estimatedCost: 0.001,
  };
}

// Call DeepSeek API
async function callDeepSeek(prompt: string): Promise<any> {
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
        { role: "system", content: FINANCE_SYSTEM_PROMPT },
        { role: "user", content: prompt },
      ],
      temperature: 0.1,
      max_tokens: 2000,
    }),
  });

  if (!response.ok) {
    throw new Error(`DeepSeek API error: ${response.status}`);
  }

  const data = await response.json();
  return parseResponse(data.choices[0].message.content);
}

// Call Google Gemini API
async function callGemini(prompt: string, imageBase64?: string): Promise<any> {
  const apiKey = Deno.env.get("GEMINI_API_KEY");
  if (!apiKey) throw new Error("GEMINI_API_KEY not configured");

  const parts: any[] = [{ text: FINANCE_SYSTEM_PROMPT + "\n\n" + prompt }];

  if (imageBase64) {
    parts.push({
      inline_data: {
        mime_type: "image/jpeg",
        data: imageBase64,
      },
    });
  }

  const response = await fetch(
    `https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent?key=${apiKey}`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        contents: [{ parts }],
      }),
    }
  );

  if (!response.ok) {
    throw new Error(`Gemini API error: ${response.status}`);
  }

  const data = await response.json();
  return parseResponse(data.candidates[0].content.parts[0].text);
}

// Call OpenAI API
async function callOpenAI(prompt: string, imageBase64?: string): Promise<any> {
  const apiKey = Deno.env.get("OPENAI_API_KEY");
  if (!apiKey) throw new Error("OPENAI_API_KEY not configured");

  const messages: any[] = [
    { role: "system", content: FINANCE_SYSTEM_PROMPT },
  ];

  if (imageBase64) {
    messages.push({
      role: "user",
      content: [
        { type: "text", text: prompt },
        {
          type: "image_url",
          image_url: { url: `data:image/jpeg;base64,${imageBase64}` },
        },
      ],
    });
  } else {
    messages.push({ role: "user", content: prompt });
  }

  const response = await fetch("https://api.openai.com/v1/chat/completions", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model: "gpt-4o",
      messages,
      temperature: 0.1,
      max_tokens: 2000,
    }),
  });

  if (!response.ok) {
    throw new Error(`OpenAI API error: ${response.status}`);
  }

  const data = await response.json();
  return parseResponse(data.choices[0].message.content);
}

// Call Claude API
async function callClaude(prompt: string): Promise<any> {
  const apiKey = Deno.env.get("ANTHROPIC_API_KEY");
  if (!apiKey) throw new Error("ANTHROPIC_API_KEY not configured");

  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "x-api-key": apiKey,
      "anthropic-version": "2024-01-01",
    },
    body: JSON.stringify({
      model: "claude-3-haiku-20240307",
      max_tokens: 2000,
      system: FINANCE_SYSTEM_PROMPT,
      messages: [{ role: "user", content: prompt }],
    }),
  });

  if (!response.ok) {
    throw new Error(`Claude API error: ${response.status}`);
  }

  const data = await response.json();
  return parseResponse(data.content[0].text);
}

// Parse AI response
function parseResponse(content: string): any {
  try {
    // Try to extract JSON from the response
    const jsonMatch = content.match(/\{[\s\S]*\}/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]);
    }
  } catch (e) {
    // If JSON parsing fails, create structured response from text
  }

  // Fallback: return text as answer
  return {
    answer: content,
    steps: [
      {
        step_number: 1,
        title: "Solution",
        content: content,
      },
    ],
  };
}

// Main handler
serve(async (req) => {
  // Handle CORS
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { text, image_base64, model: preferredModel, user_id }: SolveRequest =
      await req.json();

    // Validate input
    if (!text && !image_base64) {
      return new Response(
        JSON.stringify({ error: "Either text or image is required" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Route to appropriate model
    const route = routeProblem(text || "", !!image_base64);
    const selectedModel = preferredModel || route.model;

    // Call appropriate API
    let solution: any;

    switch (selectedModel) {
      case "deepseek":
        solution = await callDeepSeek(text || "");
        break;
      case "gemini":
        solution = await callGemini(text || "", image_base64);
        break;
      case "gpt4o":
        solution = await callOpenAI(text || "", image_base64);
        break;
      case "claude":
        solution = await callClaude(text || "");
        break;
      default:
        solution = await callDeepSeek(text || "");
    }

    // Return response
    return new Response(
      JSON.stringify({
        ...solution,
        model: selectedModel,
        cost: route.estimatedCost,
        routing_reason: route.reason,
      }),
      {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    console.error("Error solving problem:", error);
    return new Response(
      JSON.stringify({ error: error.message || "Failed to solve problem" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
