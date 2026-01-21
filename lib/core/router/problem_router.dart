import '../../shared/constants/app_constants.dart';
import '../calculators/financial_calculator.dart';
import '../calculators/bond_calculator.dart';
import '../calculators/portfolio_calculator.dart';
import '../calculators/ratio_calculator.dart';
import '../calculators/options_calculator.dart';

/// Route decision containing the selected model and reasoning
class RouteDecision {
  const RouteDecision({
    required this.model,
    required this.reason,
    required this.estimatedCost,
    this.problemType,
    this.canUseBuiltIn = false,
    this.builtInCalculatorType,
  });

  final AIModel model;
  final String reason;
  final double estimatedCost;
  final ProblemType? problemType;
  final bool canUseBuiltIn;
  final String? builtInCalculatorType;

  Map<String, dynamic> toJson() {
    return {
      'model': model.id,
      'reason': reason,
      'estimated_cost': estimatedCost,
      'problem_type': problemType?.id,
      'can_use_built_in': canUseBuiltIn,
      'built_in_calculator_type': builtInCalculatorType,
    };
  }
}

/// Smart problem router that determines the optimal AI model for each problem
class ProblemRouter {
  ProblemRouter._();

  // Pattern matchers for problem classification
  static final _tvmPatterns = RegExp(
    r'\b(present value|future value|PV|FV|NPV|IRR|PMT|annuity|perpetuity|'
    r'discount rate|compound|time value|lump sum|cash flow)\b',
    caseSensitive: false,
  );

  static final _bondPatterns = RegExp(
    r'\b(bond|coupon|YTM|yield to maturity|duration|convexity|face value|'
    r'par value|premium|discount|semi.?annual|current yield|spot rate|forward rate)\b',
    caseSensitive: false,
  );

  static final _derivativesPatterns = RegExp(
    r'\b(option|call|put|strike|exercise|black.?scholes|BSM|delta|gamma|theta|'
    r'vega|rho|futures|forward|swap|derivative|binomial|intrinsic|extrinsic|'
    r'put.?call parity|moneyness|ITM|OTM|ATM)\b',
    caseSensitive: false,
  );

  static final _equityPatterns = RegExp(
    r'\b(DDM|dividend discount|gordon growth|DCF|discounted cash flow|'
    r'free cash flow|FCFF|FCFE|P/E|P/B|EV/EBITDA|valuation|intrinsic value|'
    r'stock price|equity value|terminal value|WACC)\b',
    caseSensitive: false,
  );

  static final _portfolioPatterns = RegExp(
    r'\b(CAPM|beta|alpha|sharpe|treynor|jensen|portfolio|diversif|'
    r'systematic risk|unsystematic|market risk|risk.?free|expected return|'
    r'variance|covariance|correlation|efficient frontier|SML|CML)\b',
    caseSensitive: false,
  );

  static final _ratioPatterns = RegExp(
    r'\b(ROE|ROA|ROI|current ratio|quick ratio|acid.?test|debt.?to.?equity|'
    r'interest coverage|profit margin|gross margin|net margin|DuPont|'
    r'asset turnover|leverage|liquidity|profitability|solvency|EPS)\b',
    caseSensitive: false,
  );

  static final _accountingPatterns = RegExp(
    r'\b(depreciation|amortization|journal entry|debit|credit|'
    r'balance sheet|income statement|cash flow statement|GAAP|IFRS|'
    r'inventory|FIFO|LIFO|deferred tax|accrual|prepaid|unearned)\b',
    caseSensitive: false,
  );

  static final _taxPatterns = RegExp(
    r'\b(tax|taxable income|deduction|exemption|AMT|capital gain|'
    r'ordinary income|tax bracket|effective rate|marginal rate|'
    r'tax.?equivalent yield|after.?tax)\b',
    caseSensitive: false,
  );

  static final _ethicsPatterns = RegExp(
    r'\b(ethics|ethical|violation|standard|professional conduct|fiduciary|'
    r'conflict of interest|material nonpublic|insider|misrepresentation|'
    r'duty|diligence|loyalty|care|prudent|CFA Institute|code)\b',
    caseSensitive: false,
  );

  // Patterns indicating simple calculations
  static final _simpleCalculationPatterns = RegExp(
    r'\b(calculate|compute|find|determine|what is|solve for)\b.*\b(\d+)\b',
    caseSensitive: false,
  );

  // Patterns indicating complex problems
  static final _complexIndicators = RegExp(
    r'\b(scenario|case study|analyst report|recommend|evaluate|'
    r'compare and contrast|multi.?step|assuming|given that|suppose)\b',
    caseSensitive: false,
  );

  /// Classify the problem type based on text content
  static ProblemType classifyProblemType(String text) {
    final lowerText = text.toLowerCase();

    // Check each pattern in order of specificity
    if (_ethicsPatterns.hasMatch(lowerText)) {
      return ProblemType.ethics;
    }
    if (_derivativesPatterns.hasMatch(lowerText)) {
      return ProblemType.derivatives;
    }
    if (_bondPatterns.hasMatch(lowerText)) {
      return ProblemType.fixedIncome;
    }
    if (_portfolioPatterns.hasMatch(lowerText)) {
      return ProblemType.portfolio;
    }
    if (_equityPatterns.hasMatch(lowerText)) {
      return ProblemType.equity;
    }
    if (_ratioPatterns.hasMatch(lowerText)) {
      return ProblemType.ratios;
    }
    if (_tvmPatterns.hasMatch(lowerText)) {
      return ProblemType.tvm;
    }
    if (_accountingPatterns.hasMatch(lowerText)) {
      return ProblemType.accounting;
    }
    if (_taxPatterns.hasMatch(lowerText)) {
      return ProblemType.tax;
    }

    return ProblemType.unknown;
  }

  /// Determine complexity level of the problem
  static ProblemComplexity classifyComplexity(String text, bool hasImage) {
    final wordCount = text.split(RegExp(r'\s+')).length;

    // Ethics questions are often qualitative
    if (_ethicsPatterns.hasMatch(text)) {
      return ProblemComplexity.ethics;
    }

    // Complex indicators
    if (wordCount > 150 || _complexIndicators.hasMatch(text)) {
      return ProblemComplexity.complex;
    }

    // Simple if short with numbers
    if (wordCount < 40 && RegExp(r'\d+').hasMatch(text)) {
      return ProblemComplexity.simple;
    }

    return ProblemComplexity.standard;
  }

  /// Check if problem can be solved with built-in calculator
  static BuiltInCheck checkBuiltInCapability(String text, ProblemType type) {
    final hasNumbers = RegExp(r'\d+\.?\d*').hasMatch(text);

    if (!hasNumbers) {
      return BuiltInCheck(canUse: false, reason: 'No numeric values found');
    }

    switch (type) {
      case ProblemType.tvm:
        return _checkTVMBuiltIn(text);
      case ProblemType.fixedIncome:
        return _checkBondBuiltIn(text);
      case ProblemType.portfolio:
        return _checkPortfolioBuiltIn(text);
      case ProblemType.ratios:
        return _checkRatioBuiltIn(text);
      case ProblemType.derivatives:
        return _checkDerivativesBuiltIn(text);
      default:
        return BuiltInCheck(canUse: false, reason: 'No built-in calculator available');
    }
  }

  static BuiltInCheck _checkTVMBuiltIn(String text) {
    final lower = text.toLowerCase();

    if (RegExp(r'\b(present value|PV)\b', caseSensitive: false).hasMatch(lower) &&
        RegExp(r'\b(future value|FV|\$?\d+.*years?)\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'TVM_PV', reason: 'Present value calculation');
    }

    if (RegExp(r'\b(future value|FV)\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'TVM_FV', reason: 'Future value calculation');
    }

    if (RegExp(r'\bNPV\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'NPV', reason: 'NPV calculation');
    }

    if (RegExp(r'\bIRR\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'IRR', reason: 'IRR calculation');
    }

    if (RegExp(r'\b(PMT|payment)\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'TVM_PMT', reason: 'Payment calculation');
    }

    if (RegExp(r'\bperpetuity\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'PERPETUITY', reason: 'Perpetuity calculation');
    }

    return BuiltInCheck(canUse: false, reason: 'TVM problem requires AI assistance');
  }

  static BuiltInCheck _checkBondBuiltIn(String text) {
    final lower = text.toLowerCase();

    if (RegExp(r'\b(bond price|price of.*bond)\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'BOND_PRICE', reason: 'Bond pricing calculation');
    }

    if (RegExp(r'\bduration\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'DURATION', reason: 'Duration calculation');
    }

    if (RegExp(r'\bconvexity\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'CONVEXITY', reason: 'Convexity calculation');
    }

    if (RegExp(r'\bcurrent yield\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'CURRENT_YIELD', reason: 'Current yield calculation');
    }

    return BuiltInCheck(canUse: false, reason: 'Bond problem requires AI assistance');
  }

  static BuiltInCheck _checkPortfolioBuiltIn(String text) {
    final lower = text.toLowerCase();

    if (RegExp(r'\bCAPM\b|expected return.*beta', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'CAPM', reason: 'CAPM calculation');
    }

    if (RegExp(r'\bsharpe ratio\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'SHARPE', reason: 'Sharpe ratio calculation');
    }

    if (RegExp(r'\btreynor ratio\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'TREYNOR', reason: 'Treynor ratio calculation');
    }

    if (RegExp(r'\b(jensen|alpha)\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'ALPHA', reason: 'Alpha calculation');
    }

    if (RegExp(r'\bportfolio beta\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'PORTFOLIO_BETA', reason: 'Portfolio beta calculation');
    }

    return BuiltInCheck(canUse: false, reason: 'Portfolio problem requires AI assistance');
  }

  static BuiltInCheck _checkRatioBuiltIn(String text) {
    final lower = text.toLowerCase();

    if (RegExp(r'\bcurrent ratio\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'CURRENT_RATIO', reason: 'Current ratio calculation');
    }

    if (RegExp(r'\bquick ratio|acid.?test\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'QUICK_RATIO', reason: 'Quick ratio calculation');
    }

    if (RegExp(r'\bROE\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'ROE', reason: 'ROE calculation');
    }

    if (RegExp(r'\bROA\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'ROA', reason: 'ROA calculation');
    }

    if (RegExp(r'\bDuPont\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'DUPONT', reason: 'DuPont analysis');
    }

    if (RegExp(r'\bdebt.?to.?equity|D/E\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'DEBT_TO_EQUITY', reason: 'Debt-to-equity calculation');
    }

    if (RegExp(r'\bP/E|price.?to.?earnings\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'PE_RATIO', reason: 'P/E ratio calculation');
    }

    return BuiltInCheck(canUse: false, reason: 'Ratio problem requires AI assistance');
  }

  static BuiltInCheck _checkDerivativesBuiltIn(String text) {
    final lower = text.toLowerCase();

    if (RegExp(r'\bblack.?scholes\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'BLACK_SCHOLES', reason: 'Black-Scholes calculation');
    }

    if (RegExp(r'\bput.?call parity\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'PUT_CALL_PARITY', reason: 'Put-call parity calculation');
    }

    if (RegExp(r'\bintrinsic value\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'INTRINSIC_VALUE', reason: 'Intrinsic value calculation');
    }

    if (RegExp(r'\bdelta\b', caseSensitive: false).hasMatch(lower)) {
      return BuiltInCheck(canUse: true, calculatorType: 'DELTA', reason: 'Delta calculation');
    }

    return BuiltInCheck(canUse: false, reason: 'Derivatives problem requires AI assistance');
  }

  /// Main routing function
  static RouteDecision route({
    required String? text,
    required bool hasImage,
  }) {
    // If no text, need vision model
    if (text == null || text.isEmpty) {
      if (hasImage) {
        return const RouteDecision(
          model: AIModel.gemini,
          reason: 'Image-only input requires vision model for OCR',
          estimatedCost: 0.003,
        );
      }
      return const RouteDecision(
        model: AIModel.deepseek,
        reason: 'Default routing for empty input',
        estimatedCost: 0.001,
      );
    }

    // Classify problem
    final problemType = classifyProblemType(text);
    final complexity = classifyComplexity(text, hasImage);
    final builtInCheck = checkBuiltInCapability(text, problemType);

    // Level 0: Built-in calculator
    if (builtInCheck.canUse && !hasImage) {
      return RouteDecision(
        model: AIModel.builtIn,
        reason: builtInCheck.reason ?? 'Can solve with built-in calculator',
        estimatedCost: 0,
        problemType: problemType,
        canUseBuiltIn: true,
        builtInCalculatorType: builtInCheck.calculatorType,
      );
    }

    // Level 1: Image processing required
    if (hasImage) {
      return RouteDecision(
        model: AIModel.gemini,
        reason: 'Image/handwritten input requires vision model',
        estimatedCost: 0.003,
        problemType: problemType,
      );
    }

    // Level 2+: Route by complexity
    switch (complexity) {
      case ProblemComplexity.simple:
        return RouteDecision(
          model: AIModel.deepseek,
          reason: 'Simple calculation problem',
          estimatedCost: 0.001,
          problemType: problemType,
        );

      case ProblemComplexity.standard:
        return RouteDecision(
          model: AIModel.deepseek,
          reason: 'Standard CFA/CPA problem',
          estimatedCost: 0.001,
          problemType: problemType,
        );

      case ProblemComplexity.complex:
        return RouteDecision(
          model: AIModel.gpt4o,
          reason: 'Complex multi-step problem requires advanced reasoning',
          estimatedCost: 0.015,
          problemType: problemType,
        );

      case ProblemComplexity.ethics:
        return RouteDecision(
          model: AIModel.claude,
          reason: 'Ethics question benefits from nuanced reasoning',
          estimatedCost: 0.002,
          problemType: problemType,
        );
    }
  }
}

/// Result of built-in capability check
class BuiltInCheck {
  const BuiltInCheck({
    required this.canUse,
    this.calculatorType,
    this.reason,
  });

  final bool canUse;
  final String? calculatorType;
  final String? reason;
}

/// Problem complexity levels
enum ProblemComplexity {
  simple,
  standard,
  complex,
  ethics,
}
