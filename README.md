# FinGenius - AI-Powered Financial Exam Solver

A modern Flutter mobile application that helps CFA, CPA, CMA, and other financial certification candidates solve exam problems instantly using AI and smart camera scanning.

## Screenshots

<p align="center">
  <img src="designs/home_screen.png" width="200" alt="Home Screen"/>
  <img src="designs/scan_screen.png" width="200" alt="Scan Screen"/>
  <img src="designs/solution_screen.png" width="200" alt="Solution Screen"/>
</p>
<p align="center">
  <img src="designs/progress-screen.png" width="200" alt="Progress Screen"/>
  <img src="designs/calculator-screen.png" width="200" alt="Calculator Screen"/>
  <img src="designs/ai-tutor-screen.png" width="200" alt="AI Tutor Screen"/>
</p>

## Features

- **Smart Camera Scanning**: Point your camera at any financial exam problem for instant recognition
- **AI-Powered Solutions**: Intelligent model routing for accurate, cost-optimized answers
- **Step-by-Step Explanations**: Detailed breakdowns with formulas and calculations
- **Built-in Calculators**: Zero-cost TVM, Bond, CAPM, NPV/IRR, and more
- **AI Tutor Mode**: Interactive chat for follow-up questions and deeper understanding
- **Progress Tracking**: Monitor study progress with performance charts and topic mastery
- **Exam Readiness Score**: Visual dashboard showing your preparation level
- **Dark/Light Theme**: Modern UI with smooth animations

## Tech Stack

- **Frontend**: Flutter 3.2+ with Riverpod state management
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
│   ├── calculators/     # Calculator UI (TVM, Bond, CAPM, NPV)
│   ├── home/            # Dashboard with exam readiness
│   ├── progress/        # Analytics & topic mastery
│   ├── scan/            # Camera scanning with viewfinder
│   ├── settings/        # App settings
│   ├── solve/           # Step-by-step solution display
│   └── tutor/           # AI tutor chat interface
└── shared/
    ├── constants/       # App constants
    ├── theme/           # Theme configuration (dark/light)
    ├── utils/           # Utility functions
    └── widgets/         # Reusable widgets

supabase/
├── functions/           # Edge Functions
│   ├── solve-problem/   # Main problem solving endpoint
│   └── follow-up/       # AI tutor follow-up handler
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
git clone https://github.com/vcenk/FinGenius.git
cd FinGenius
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

### Time Value of Money (TVM)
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

## UI/UX Design

The app features a modern dark theme design with:
- Primary color: `#6467F2` (Indigo/Purple)
- Emerald accent: `#10B981`
- Smooth animations and transitions
- Card-based layouts with subtle shadows
- Gradient backgrounds and glow effects

Design mockups are available in the `designs/` folder.

## License

MIT License - see LICENSE file for details.

## Contributing

Contributions are welcome! Please open a pull request or issue on GitHub.

## Support

For support, please open an issue on GitHub.
