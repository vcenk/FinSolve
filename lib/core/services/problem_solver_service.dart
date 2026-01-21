import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../shared/constants/app_constants.dart';
import '../models/problem.dart';
import '../router/problem_router.dart';
import '../providers/auth_provider.dart';

/// Service for solving financial problems
class ProblemSolverService {
  ProblemSolverService(this._supabase);

  final SupabaseClient _supabase;
  final _uuid = const Uuid();

  /// Solve a problem with smart routing
  Future<SolvedProblem> solveProblem(SolveProblemInput input) async {
    // Generate problem ID
    final problemId = _uuid.v4();

    // Get problem text (from input or extracted from image)
    final text = input.text ?? '';
    final hasImage = input.hasImage;

    // Route the problem to appropriate model
    final routeDecision = ProblemRouter.route(
      text: text,
      hasImage: hasImage,
    );

    Solution solution;

    // Check cache first (unless using built-in calculator)
    if (routeDecision.model != AIModel.builtIn) {
      final cached = await _checkCache(text);
      if (cached != null) {
        return SolvedProblem(
          problem: Problem(
            id: problemId,
            text: text,
            imageUrl: input.imageUrl,
            type: routeDecision.problemType ?? ProblemType.unknown,
            createdAt: DateTime.now(),
          ),
          solution: cached.copyWith(problemId: problemId),
        );
      }
    }

    // Solve based on route decision
    switch (routeDecision.model) {
      case AIModel.builtIn:
        solution = await _solveWithBuiltIn(
          problemId: problemId,
          text: text,
          calculatorType: routeDecision.builtInCalculatorType ?? '',
        );
        break;

      case AIModel.cache:
        // Already handled above
        throw Exception('Cache miss but routed to cache');

      case AIModel.deepseek:
      case AIModel.gemini:
      case AIModel.gpt4o:
      case AIModel.claude:
        solution = await _solveWithAI(
          problemId: problemId,
          text: text,
          imageBase64: input.imageBase64,
          model: routeDecision.model,
        );
        break;
    }

    // Create problem record
    final problem = Problem(
      id: problemId,
      text: text,
      imageUrl: input.imageUrl,
      type: routeDecision.problemType ?? ProblemType.unknown,
      createdAt: DateTime.now(),
    );

    // Cache the result (for AI-generated solutions)
    if (routeDecision.model != AIModel.builtIn && text.isNotEmpty) {
      await _cacheResult(text, solution);
    }

    return SolvedProblem(problem: problem, solution: solution);
  }

  /// Check cache for similar problem
  Future<Solution?> _checkCache(String text) async {
    if (text.isEmpty) return null;

    final hash = _hashProblem(text);

    try {
      final response = await _supabase
          .from('problem_cache')
          .select()
          .eq('problem_hash', hash)
          .maybeSingle();

      if (response != null) {
        // Increment hit count
        await _supabase
            .from('problem_cache')
            .update({'hit_count': response['hit_count'] + 1})
            .eq('id', response['id']);

        return Solution(
          problemId: '',
          answer: response['solution'] as String,
          steps: (response['steps'] as List<dynamic>?)
                  ?.map((s) => SolutionStep.fromJson(s as Map<String, dynamic>))
                  .toList() ??
              [],
          model: AIModel.cache,
          cost: 0,
        );
      }
    } catch (e) {
      // Cache miss, continue with solving
    }

    return null;
  }

  /// Cache the solution
  Future<void> _cacheResult(String text, Solution solution) async {
    final hash = _hashProblem(text);

    try {
      await _supabase.from('problem_cache').upsert({
        'problem_hash': hash,
        'problem_type': solution.problemId,
        'solution': solution.answer,
        'steps': solution.steps.map((s) => s.toJson()).toList(),
        'hit_count': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Caching failure is non-critical
    }
  }

  /// Generate hash for problem text
  String _hashProblem(String text) {
    // Normalize text: lowercase, remove extra whitespace
    final normalized = text.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
    final bytes = utf8.encode(normalized);
    return sha256.convert(bytes).toString();
  }

  /// Solve with built-in calculator
  Future<Solution> _solveWithBuiltIn({
    required String problemId,
    required String text,
    required String calculatorType,
  }) async {
    // Parse numbers from text
    final numbers = _extractNumbers(text);

    // This would be expanded to handle each calculator type
    // For now, return a placeholder that indicates built-in capability
    return Solution(
      problemId: problemId,
      answer: 'Built-in calculator result',
      steps: [
        SolutionStep(
          stepNumber: 1,
          title: 'Problem Classification',
          content: 'Identified as $calculatorType problem',
        ),
        SolutionStep(
          stepNumber: 2,
          title: 'Extracted Values',
          content: 'Found values: ${numbers.join(", ")}',
        ),
      ],
      model: AIModel.builtIn,
      cost: 0,
    );
  }

  /// Solve with AI model via Supabase Edge Function
  Future<Solution> _solveWithAI({
    required String problemId,
    required String text,
    String? imageBase64,
    required AIModel model,
  }) async {
    try {
      final response = await _supabase.functions.invoke(
        'solve-problem',
        body: {
          'text': text,
          'image_base64': imageBase64,
          'model': model.id,
        },
      );

      if (response.status != 200) {
        throw Exception('API error: ${response.status}');
      }

      final data = response.data as Map<String, dynamic>;

      return Solution(
        problemId: problemId,
        answer: data['answer'] as String? ?? '',
        steps: (data['steps'] as List<dynamic>?)
                ?.map((s) => SolutionStep.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
        model: model,
        cost: model.costPerProblem,
        concept: data['concept'] as String?,
        formula: data['formula'] as String?,
        givenValues: data['given_values'] as Map<String, dynamic>?,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to solve problem: $e');
    }
  }

  /// Extract numbers from problem text
  List<double> _extractNumbers(String text) {
    final matches = RegExp(r'[\d,]+\.?\d*').allMatches(text);
    return matches
        .map((m) => double.tryParse(m.group(0)?.replaceAll(',', '') ?? ''))
        .where((n) => n != null)
        .cast<double>()
        .toList();
  }
}

/// Extension for Solution to create copy with new problemId
extension SolutionCopy on Solution {
  Solution copyWith({String? problemId}) {
    return Solution(
      problemId: problemId ?? this.problemId,
      answer: answer,
      steps: steps,
      model: model,
      cost: cost,
      concept: concept,
      formula: formula,
      givenValues: givenValues,
      createdAt: createdAt,
    );
  }
}

/// Provider for problem solver service
final problemSolverServiceProvider = Provider<ProblemSolverService>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return ProblemSolverService(supabase);
});

/// State for current problem being solved
class ProblemSolverState {
  const ProblemSolverState({
    this.isLoading = false,
    this.solvedProblem,
    this.error,
  });

  final bool isLoading;
  final SolvedProblem? solvedProblem;
  final String? error;

  ProblemSolverState copyWith({
    bool? isLoading,
    SolvedProblem? solvedProblem,
    String? error,
  }) {
    return ProblemSolverState(
      isLoading: isLoading ?? this.isLoading,
      solvedProblem: solvedProblem ?? this.solvedProblem,
      error: error,
    );
  }
}

/// Notifier for problem solving state
class ProblemSolverNotifier extends StateNotifier<ProblemSolverState> {
  ProblemSolverNotifier(this._service) : super(const ProblemSolverState());

  final ProblemSolverService _service;

  Future<void> solveProblem(SolveProblemInput input) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _service.solveProblem(input);
      state = state.copyWith(
        isLoading: false,
        solvedProblem: result,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearState() {
    state = const ProblemSolverState();
  }
}

/// Provider for problem solver state
final problemSolverProvider =
    StateNotifierProvider<ProblemSolverNotifier, ProblemSolverState>((ref) {
  final service = ref.watch(problemSolverServiceProvider);
  return ProblemSolverNotifier(service);
});
