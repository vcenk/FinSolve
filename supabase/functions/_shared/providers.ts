// Shared provider utilities for Supabase Edge Functions

export const FINANCE_SYSTEM_PROMPT = `You are an expert CFA/CPA exam tutor helping students understand financial concepts.

When explaining:
- Use clear, step-by-step explanations
- Include relevant formulas with variable definitions
- Provide intuition behind the concepts
- Give practical examples when helpful
- Be precise with calculations and units

Keep responses focused and educational.`;

export const FOLLOWUP_SYSTEM_PROMPT = `You are an AI tutor helping a student understand a financial problem they just solved.

Context: The student has just worked through a financial calculation and wants to understand it better.

Guidelines:
- Build on the previous solution context
- Explain concepts at an appropriate level
- Use analogies when helpful
- Encourage understanding over memorization
- Keep responses concise but thorough`;

// API call utilities
export async function callDeepSeekChat(
  messages: { role: string; content: string }[],
  systemPrompt: string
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
        { role: "system", content: systemPrompt },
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

// Problem type classifier
export function classifyProblemType(text: string): string {
  const patterns: { [key: string]: RegExp } = {
    TVM: /\b(PV|FV|NPV|IRR|PMT|present value|future value|annuity)\b/i,
    FIXED_INCOME: /\b(bond|coupon|YTM|duration|convexity)\b/i,
    DERIVATIVES: /\b(option|call|put|strike|black.scholes|delta)\b/i,
    EQUITY: /\b(DDM|dividend|DCF|valuation|P\/E|FCFF|FCFE)\b/i,
    PORTFOLIO: /\b(CAPM|beta|sharpe|treynor|portfolio|diversif)\b/i,
    RATIOS: /\b(ROE|ROA|current ratio|quick ratio|DuPont)\b/i,
    ACCOUNTING: /\b(depreciation|journal|debit|credit|GAAP)\b/i,
    TAX: /\b(tax|taxable|deduction|capital gain)\b/i,
    ETHICS: /\b(ethics|violation|standard|fiduciary)\b/i,
  };

  for (const [type, pattern] of Object.entries(patterns)) {
    if (pattern.test(text)) {
      return type;
    }
  }

  return "UNKNOWN";
}

// Cost estimation
export function estimateCost(model: string, tokensIn: number, tokensOut: number): number {
  const rates: { [key: string]: { input: number; output: number } } = {
    deepseek: { input: 0.0001, output: 0.0002 },
    gemini: { input: 0.00025, output: 0.0005 },
    gpt4o: { input: 0.005, output: 0.015 },
    claude: { input: 0.00025, output: 0.00125 },
  };

  const rate = rates[model] || rates.deepseek;
  return (tokensIn / 1000) * rate.input + (tokensOut / 1000) * rate.output;
}
