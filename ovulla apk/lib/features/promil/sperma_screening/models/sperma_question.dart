enum ScreeningInputType {
  integer,
  decimal,
}

class SpermaOption {
  final String label;
  final String? helperText;
  final int score;

  const SpermaOption({
    required this.label,
    this.helperText,
    required this.score,
  });
}

class SpermaQuestion {
  final String id;
  final String question;
  final String? category;
  final ScreeningInputType inputType;
  final String placeholder;
  final String? unitLabel;
  final String? helperText;
  final double minValue;
  final double maxValue;
  final List<SpermaOption> options;

  const SpermaQuestion({
    required this.id,
    required this.question,
    this.category,
    this.inputType = ScreeningInputType.integer,
    this.placeholder = '',
    this.unitLabel,
    this.helperText,
    this.minValue = 0,
    this.maxValue = 100,
    this.options = const [],
  });
}