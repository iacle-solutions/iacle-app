/// Reads a money string into integer cents.
///
/// Accepted: optional leading `-` or `+`, optional `$`, spaces (including
/// no-break and thin spaces) as thousands separators, `.` or `,` as the
/// decimal mark with at most two decimals, and the other mark as thousands
/// separator when both appear (the last one is the decimal mark).
///
/// Refused with [AmbiguousAmountException]: a single separator followed by
/// exactly three digits such as `1,234` or `1.234`, which could be either a
/// thousands separator or a decimal mark. Anything else that is not a plain
/// number throws [FormatException]. An empty string is not a number: callers
/// decide whether blank means zero.
library;

class AmbiguousAmountException extends FormatException {
  const AmbiguousAmountException(String source)
    : super('ambiguous amount', source);
}

int parseMoneyToCents(String input) {
  var s = input.trim().replaceAll(RegExp('[    ]'), '');
  if (s.startsWith(r'$')) s = s.substring(1);
  var negative = false;
  if (s.startsWith('-')) {
    negative = true;
    s = s.substring(1);
  } else if (s.startsWith('+')) {
    s = s.substring(1);
  }
  if (s.startsWith(r'$')) s = s.substring(1);
  if (s.isEmpty || !RegExp(r'^[0-9.,]+$').hasMatch(s)) {
    throw FormatException('not a number', input);
  }

  final lastDot = s.lastIndexOf('.');
  final lastComma = s.lastIndexOf(',');
  String intPart;
  String fracPart = '';

  if (lastDot >= 0 && lastComma >= 0) {
    final decimalAt = lastDot > lastComma ? lastDot : lastComma;
    final thousands = lastDot > lastComma ? ',' : '.';
    final decimalMark = lastDot > lastComma ? '.' : ',';
    intPart = s.substring(0, decimalAt);
    fracPart = s.substring(decimalAt + 1);
    if (fracPart.contains(thousands) || fracPart.contains(decimalMark)) {
      throw FormatException('not a number', input);
    }
    if (intPart.contains(decimalMark)) {
      throw FormatException('not a number', input);
    }
    _checkGroups(intPart.split(thousands), input);
    intPart = intPart.replaceAll(thousands, '');
  } else if (lastDot >= 0 || lastComma >= 0) {
    final mark = lastDot >= 0 ? '.' : ',';
    final parts = s.split(mark);
    if (parts.length > 2) {
      // Repeated single mark: only valid as thousands grouping.
      _checkGroups(parts, input);
      intPart = parts.join();
    } else {
      intPart = parts[0];
      fracPart = parts[1];
      if (fracPart.length == 3 && intPart.isNotEmpty) {
        throw AmbiguousAmountException(input);
      }
    }
  } else {
    intPart = s;
  }

  if (fracPart.length > 2 ||
      !RegExp(r'^[0-9]*$').hasMatch(fracPart) ||
      !RegExp(r'^[0-9]*$').hasMatch(intPart) ||
      (intPart.isEmpty && fracPart.isEmpty)) {
    throw FormatException('not a number', input);
  }
  final whole = intPart.isEmpty ? 0 : int.parse(intPart);
  final cents = fracPart.isEmpty ? 0 : int.parse(fracPart.padRight(2, '0'));
  final total = whole * 100 + cents;
  return negative ? -total : total;
}

void _checkGroups(List<String> groups, String input) {
  if (groups.first.isEmpty || groups.first.length > 3) {
    throw FormatException('not a number', input);
  }
  for (final g in groups.skip(1)) {
    if (g.length != 3) throw FormatException('not a number', input);
  }
}
