import 'package:equatable/equatable.dart';
import '../../shared/constants/app_constants.dart';

/// Represents a financial problem to be solved
class Problem extends Equatable {
  const Problem({
    required this.id,
    this.userId,
    required this.text,
    this.imageUrl,
    required this.type,
    this.createdAt,
  });

  final String id;
  final String? userId;
  final String text;
  final String? imageUrl;
  final ProblemType type;
  final DateTime? createdAt;

  factory Problem.fromJson(Map<String, dynamic> json) {
    return Problem(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      text: json['problem_text'] as String,
      imageUrl: json['problem_image_url'] as String?,
      type: ProblemType.values.firstWhere(
        (t) => t.id == json['problem_type'],
        orElse: () => ProblemType.unknown,
      ),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'problem_text': text,
      'problem_image_url': imageUrl,
      'problem_type': type.id,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Problem copyWith({
    String? id,
    String? userId,
    String? text,
    String? imageUrl,
    ProblemType? type,
    DateTime? createdAt,
  }) {
    return Problem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      text: text ?? this.text,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, text, imageUrl, type, createdAt];
}

/// Represents a step in the solution
class SolutionStep extends Equatable {
  const SolutionStep({
    required this.stepNumber,
    required this.title,
    required this.content,
    this.formula,
    this.calculation,
  });

  final int stepNumber;
  final String title;
  final String content;
  final String? formula;
  final String? calculation;

  factory SolutionStep.fromJson(Map<String, dynamic> json) {
    return SolutionStep(
      stepNumber: json['step_number'] as int,
      title: json['title'] as String,
      content: json['content'] as String,
      formula: json['formula'] as String?,
      calculation: json['calculation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step_number': stepNumber,
      'title': title,
      'content': content,
      'formula': formula,
      'calculation': calculation,
    };
  }

  @override
  List<Object?> get props => [stepNumber, title, content, formula, calculation];
}

/// Represents a complete solution to a problem
class Solution extends Equatable {
  const Solution({
    required this.problemId,
    required this.answer,
    required this.steps,
    required this.model,
    required this.cost,
    this.concept,
    this.formula,
    this.givenValues,
    this.createdAt,
  });

  final String problemId;
  final String answer;
  final List<SolutionStep> steps;
  final AIModel model;
  final double cost;
  final String? concept;
  final String? formula;
  final Map<String, dynamic>? givenValues;
  final DateTime? createdAt;

  factory Solution.fromJson(Map<String, dynamic> json) {
    return Solution(
      problemId: json['problem_id'] as String,
      answer: json['answer'] as String,
      steps: (json['steps'] as List<dynamic>?)
              ?.map((s) => SolutionStep.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      model: AIModel.values.firstWhere(
        (m) => m.id == json['model'],
        orElse: () => AIModel.deepseek,
      ),
      cost: (json['cost'] as num?)?.toDouble() ?? 0,
      concept: json['concept'] as String?,
      formula: json['formula'] as String?,
      givenValues: json['given_values'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'problem_id': problemId,
      'answer': answer,
      'steps': steps.map((s) => s.toJson()).toList(),
      'model': model.id,
      'cost': cost,
      'concept': concept,
      'formula': formula,
      'given_values': givenValues,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        problemId,
        answer,
        steps,
        model,
        cost,
        concept,
        formula,
        givenValues,
        createdAt,
      ];
}

/// Represents a solved problem with its solution
class SolvedProblem extends Equatable {
  const SolvedProblem({
    required this.problem,
    required this.solution,
  });

  final Problem problem;
  final Solution solution;

  @override
  List<Object?> get props => [problem, solution];
}

/// Input for solving a problem
class SolveProblemInput extends Equatable {
  const SolveProblemInput({
    this.text,
    this.imageBase64,
    this.imageUrl,
  });

  final String? text;
  final String? imageBase64;
  final String? imageUrl;

  bool get hasImage => imageBase64 != null || imageUrl != null;
  bool get hasText => text != null && text!.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      if (text != null) 'text': text,
      if (imageBase64 != null) 'image_base64': imageBase64,
      if (imageUrl != null) 'image_url': imageUrl,
    };
  }

  @override
  List<Object?> get props => [text, imageBase64, imageUrl];
}
