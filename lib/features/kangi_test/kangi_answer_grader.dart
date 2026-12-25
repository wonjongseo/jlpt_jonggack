enum KangiAnswerStatus { correct, partial, incorrect }

class KangiAnswerResult {
  const KangiAnswerResult({required this.status, this.missingCount = 0});

  final KangiAnswerStatus status;
  final int missingCount;
}

class KangiAnswerGrader {
  static KangiAnswerResult grade(String input, String answer) {
    final expected = _split(answer);
    final entered = _split(input);
    if (entered.isEmpty) {
      return const KangiAnswerResult(status: KangiAnswerStatus.incorrect);
    }

    final isComplete = _joinedMatch(input, expected);
    final invalid = entered.any((value) => !expected.contains(value));
    final missing = expected.where((value) => !entered.contains(value)).length;

    if (isComplete || (!invalid && missing == 0)) {
      return const KangiAnswerResult(status: KangiAnswerStatus.correct);
    }
    if (!invalid && missing > 0) {
      return KangiAnswerResult(
        status: KangiAnswerStatus.partial,
        missingCount: missing,
      );
    }
    if (_joinedSubsetMatch(input, expected)) {
      return KangiAnswerResult(
        status: KangiAnswerStatus.partial,
        missingCount: missing,
      );
    }
    return const KangiAnswerResult(status: KangiAnswerStatus.incorrect);
  }

  static List<String> _split(String value) => value
      .split(RegExp(r'[,、/／]'))
      .map(_normalize)
      .where((value) => value.isNotEmpty)
      .toSet()
      .toList();

  static String _normalize(String value) =>
      value.replaceAll(RegExp(r'\s+'), '').replaceAll('／', '/');

  static bool _joinedMatch(String input, List<String> answers) {
    return _match(_normalize(input), answers, requireAll: true);
  }

  static bool _joinedSubsetMatch(String input, List<String> answers) {
    return _match(_normalize(input), answers, requireAll: false);
  }

  static bool _match(
    String input,
    List<String> answers, {
    required bool requireAll,
  }) {
    bool visit(String value, List<String> remaining, bool used) {
      if (value.isEmpty) {
        return used && (requireAll ? remaining.isEmpty : remaining.length < answers.length);
      }
      for (var i = 0; i < remaining.length; i++) {
        final answer = remaining[i];
        if (value.startsWith(answer)) {
          final next = [...remaining]..removeAt(i);
          if (visit(value.substring(answer.length), next, true)) return true;
        }
      }
      return false;
    }

    return visit(input, [...answers], false);
  }
}
