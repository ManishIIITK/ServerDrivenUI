class ExpressionEvaluator {
  static bool evaluateCondition(String condition, Map<String, dynamic> state) {
    if (condition.isEmpty) return true;

    final regex = RegExp(r"([a-zA-Z0-9_]+)\s*(==|!=|>|<|>=|<=)\s*['" "(]?([^'" "]+)['" ")]*");
    final match = regex.firstMatch(condition);

    if (match != null && match.groupCount >= 3) {
      final field = match.group(1)!;
      final operator = match.group(2)!;
      final expectedValString = match.group(3)!;

      final actualVal = state[field];
      if (actualVal == null) return false;

      if (['>', '<', '>=', '<='].contains(operator)) {
        final actualNum = num.tryParse(actualVal.toString());
        final expectedNum = num.tryParse(expectedValString);

        if (actualNum != null && expectedNum != null) {
          switch (operator) {
            case '>': return actualNum > expectedNum;
            case '<': return actualNum < expectedNum;
            case '>=': return actualNum >= expectedNum;
            case '<=': return actualNum <= expectedNum;
          }
        }
        return false;
      }

      if (operator == '==') {
        return actualVal.toString() == expectedValString;
      } else if (operator == '!=') {
        return actualVal.toString() != expectedValString;
      }
    }

    return true;
  }
  static String interpolate(String text, Map<String, dynamic> state) {
    var result = text;
    final regex = RegExp(r'\$\{([a-zA-Z0-9_]+)\}');
    final matches = regex.allMatches(text);

    for (var match in matches) {
      final key = match.group(1)!;
      final value = state[key]?.toString() ?? '';
      result = result.replaceAll('\${$key}', value);
    }
    return result;
  }
}
