# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

FinGenius is a Flutter mobile app providing AI-powered solutions for financial exam problems (CFA, CPA, CMA, FRM). It uses intelligent routing to select the most cost-effective AI model while providing step-by-step explanations.

## Tech Stack

- **Frontend**: Flutter 3.2+, Dart 3.2+, Riverpod (state), GoRouter (navigation)
- **Backend**: Supabase (auth, PostgreSQL, Edge Functions, storage)
- **AI Models**: DeepSeek V3, Google Gemini Flash, GPT-4o, Claude Haiku

## Commands

```bash
# Flutter
flutter pub get                           # Install dependencies
flutter run                               # Run debug mode
flutter run --release                     # Run release mode
flutter analyze                           # Lint code
flutter test                              # Run tests

# Code generation (Riverpod/models)
flutter pub run build_runner build        # Generate once
flutter pub run build_runner watch        # Watch mode

# Supabase
supabase start                            # Start local stack
supabase db push                          # Apply migrations
supabase functions deploy                 # Deploy Edge Functions
```

## Architecture

### Smart Problem Router (`lib/core/router/problem_router.dart`)
Routes problems to minimize cost:
- Level 0: Built-in calculators ($0)
- Level 1: Cache check ($0)
- Level 2: DeepSeek ($0.001) - Standard problems
- Level 3: Gemini ($0.003) - Image/OCR
- Level 4: GPT-4o ($0.015) - Complex multi-step
- Level 5: Claude ($0.002) - Ethics questions

### State Management
Riverpod providers in `lib/core/providers/`:
- `authStateProvider`: Auth state stream
- `userProfileProvider`: User profile from database
- `problemSolverProvider`: Problem solving workflow

### Project Structure
```
lib/
├── main.dart                    # Entry point, Supabase init
├── core/
│   ├── calculators/            # TVM, bonds, portfolio, ratios, options
│   ├── models/                 # Problem, Solution, UserProfile
│   ├── providers/              # Riverpod providers
│   ├── router/                 # GoRouter + problem routing
│   └── services/               # Problem solver service
├── features/                   # Feature screens (auth, scan, solve, tutor, etc.)
└── shared/
    ├── constants/              # App config, enums, pricing
    ├── theme/                  # Colors, typography, design system
    └── widgets/                # Reusable components

supabase/
├── functions/
│   ├── solve-problem/          # Main AI solving endpoint
│   ├── follow-up/              # Tutor chat endpoint
│   └── _shared/providers.ts    # Shared API utilities
└── migrations/                 # Database schema with RLS
```

### Database Tables
All have Row Level Security (RLS) enforcing user isolation:
- `profiles`: User profile, subscription tier, monthly solve count
- `problems`: Solved problems with solutions
- `problem_cache`: SHA-256 hash-based solution cache
- `conversations`: Tutor chat history

### Subscription Tiers
- `free`: 20 solves/month, 2 follow-ups
- `starter`: 300 solves/month, 5 follow-ups
- `pro`: 1000 solves/month, unlimited follow-ups
- `unlimited`: 3000 solves/month, unlimited follow-ups

## Key Patterns

- **Calculators** inherit from `FinancialCalculator` and generate step-by-step solutions
- **Problem types**: TVM, Fixed Income, Derivatives, Equity, Portfolio, Ratios, Accounting, Tax, Ethics
- **Edge Functions** return structured JSON with solution steps
- **Theme** uses Material 3 with primary indigo (#6366F1), emerald secondary (#10B981)
