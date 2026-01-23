# FinGenius - AI-Powered Financial Exam Solver

A Flutter mobile application that helps CFA, CPA, CMA, and other financial certification candidates solve exam problems instantly by scanning them with their phone camera.

## Features

- **Camera Scanning**: Point your camera at any financial exam problem
- **Smart AI Routing**: Intelligent model selection for cost optimization
- **Built-in Calculators**: Zero-cost calculations for common formulas
- **Step-by-Step Solutions**: Detailed explanations for each problem
- **AI Tutor Mode**: Follow-up questions for deeper understanding
- **Progress Tracking**: Monitor your study progress by topic

## Tech Stack

- **Frontend**: Flutter with Riverpod state management
- **Backend**: Supabase (Auth, Database, Edge Functions, Storage)
- **AI Models**: DeepSeek, Gemini Flash, GPT-4o, Claude Haiku
- **Payments**: RevenueCat

## Project Structure

```
lib/
├── core/
│   ├── calculators/     # Built-in financial calculators
│   ├── models/          # Data models
│   ├── providers/       # Riverpod providers
│   ├── router/          # Navigation & smart routing
│   └── services/        # Business logic services
├── features/
│   ├── auth/            # Authentication screens
│   ├── calculators/     # Calculator UI screens
│   ├── home/            # Home screen
│   ├── progress/        # Progress tracking
│   ├── scan/            # Camera scanning
│   ├── settings/        # App settings
│   ├── solve/           # Solution display
│   └── tutor/           # AI tutor chat
└── shared/
    ├── constants/       # App constants
    ├── theme/           # Theme configuration
    ├── utils/           # Utility functions
    └── widgets/         # Reusable widgets

supabase/
├── functions/           # Edge Functions
│   ├── solve-problem/   # Main problem solving
│   └── follow-up/       # AI tutor follow-ups
└── migrations/          # Database schema
```

## Getting Started

### Prerequisites

- Flutter SDK >= 3.2.0
- Dart >= 3.2.0
- Supabase CLI
- API Keys for: OpenAI, DeepSeek, Google Gemini, Anthropic

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/fingenius.git
cd fingenius
```

2. Install dependencies:
```bash
flutter pub get
```

3. Set up environment variables:
```bash
cp .env.example .env
# Edit .env with your API keys
```

4. Set up Supabase:
```bash
supabase start
supabase db push
supabase functions deploy
```

5. Run the app:
```bash
flutter run
```

## Built-in Calculators

### Time Value of Money
- Present Value (PV)
- Future Value (FV)
- Net Present Value (NPV)
- Internal Rate of Return (IRR)
- Payment (PMT)
- Perpetuity

### Fixed Income
- Bond Price
- Yield to Maturity
- Macaulay Duration
- Modified Duration
- Convexity

### Portfolio Management
- CAPM Expected Return
- Portfolio Beta
- Sharpe Ratio
- Treynor Ratio
- Jensen's Alpha

### Financial Ratios
- Liquidity (Current, Quick, Cash)
- Profitability (ROE, ROA, Margins)
- Leverage (D/E, Interest Coverage)
- Valuation (P/E, P/B, EV/EBITDA)
- DuPont Analysis

### Derivatives
- Black-Scholes (Call/Put)
- Put-Call Parity
- Option Greeks

## Smart Router

The smart router optimizes costs by routing problems to the most appropriate AI model:

| Level | Model | Cost/Problem | Use Case |
|-------|-------|--------------|----------|
| 0 | Built-in | $0 | Standard formulas |
| 1 | Cache | $0 | Previously solved |
| 2 | DeepSeek | $0.001 | Standard problems |
| 3 | Gemini | $0.003 | Image/OCR problems |
| 4 | GPT-4o | $0.015 | Complex problems |
| 5 | Claude | $0.002 | Ethics questions |

## API Keys Required

| Service | Purpose | Sign Up |
|---------|---------|---------|
| Supabase | Backend | supabase.com |
| OpenAI | GPT-4o | platform.openai.com |
| DeepSeek | Primary model | platform.deepseek.com |
| Google Gemini | Vision/OCR | ai.google.dev |
| Anthropic | Ethics | console.anthropic.com |
| RevenueCat | Payments | revenuecat.com |

## Environment Variables

```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
OPENAI_API_KEY=sk-...
DEEPSEEK_API_KEY=...
GEMINI_API_KEY=...
ANTHROPIC_API_KEY=...
REVENUECAT_API_KEY=...
```

## License

MIT License - see LICENSE file for details.

## Contributing

Contributions are welcome! Please read our contributing guidelines.

## Support

For support, please open an issue on GitHub or contact support@fingenius.app.
