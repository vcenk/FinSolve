# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

FinGenius is a Flutter mobile app providing AI-powered solutions for financial exam problems (CFA, CPA, CMA, FRM). It uses intelligent routing to select the most cost-effective AI model while providing step-by-step explanations.

**Repository**: https://github.com/vcenk/FinGenius

## Tech Stack

- **Frontend**: Flutter 3.2+, Dart 3.2+, Riverpod (state), GoRouter (navigation)
- **Backend**: Supabase (auth, PostgreSQL, Edge Functions, storage)
- **AI Models**: DeepSeek V3, Google Gemini Flash, GPT-4o, Claude Haiku
- **Platforms**: Android, iOS, Web, Windows

## Commands

```bash
# Flutter
flutter pub get                           # Install dependencies
flutter run                               # Run debug mode
flutter run --release                     # Run release mode
flutter analyze                           # Lint code
flutter test                              # Run tests
flutter build web                         # Build for web
flutter build apk                         # Build Android APK

# Code generation (Riverpod/models)
flutter pub run build_runner build        # Generate once
flutter pub run build_runner watch        # Watch mode

# Supabase
supabase start                            # Start local stack
supabase db push                          # Apply migrations
supabase functions deploy                 # Deploy Edge Functions
supabase functions deploy solve-problem   # Deploy specific function
supabase functions deploy follow-up       # Deploy follow-up function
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
├── features/
│   ├── auth/                   # Login/signup screens
│   ├── calculators/            # Calculator suite (TVM, Bond, CAPM, NPV)
│   ├── home/                   # Dashboard with exam readiness
│   ├── progress/               # Analytics & topic mastery tracking
│   ├── scan/                   # Camera viewfinder for problem capture
│   ├── settings/               # App settings
│   ├── solve/                  # Step-by-step solution timeline
│   └── tutor/                  # AI tutor chat interface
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

designs/                        # Google Stitch UI mockups (HTML + PNG)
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

## UI/UX Design

Design mockups are in `designs/` folder. Theme colors (`lib/shared/theme/app_theme.dart`):
- Primary: `#6467F2` (Indigo/Purple)
- Emerald Accent: `#10B981`
- Dark Background: `#101122`
- Dark Surface: `#191A33`
- Dark Card: `#1E1F3D`
- Dark Border: `#323367`

## Key Patterns

- **Calculators** inherit from `FinancialCalculator` and generate step-by-step solutions
- **Problem types**: TVM, Fixed Income, Derivatives, Equity, Portfolio, Ratios, Accounting, Tax, Ethics
- **Edge Functions** return structured JSON with solution steps
- **Theme** supports dark/light mode with Material 3 styling
- **Animations** use `AnimationController` with fade transitions on all screens

## Screen Features

| Screen | Key Components |
|--------|----------------|
| Home | Circular exam readiness progress, quick actions, recent problems list |
| Scan | Camera viewfinder with animated scan line, mode tabs (Single/Batch) |
| Solution | Step-by-step timeline, formula boxes, variables grid, final result card |
| Progress | Exam countdown, performance chart, topic mastery with status indicators |
| Calculator | Search bar, featured TVM card, 2-column calculator grid |
| AI Tutor | Chat bubbles with avatars, suggestion chips, formula rendering |
