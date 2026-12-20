/// Minimal RFC 4180 style CSV reader: quoted fields, doubled quotes,
/// CRLF/LF/CR line ends, quoted newlines, and a configurable delimiter.
library;

class CsvRecord {
  /// 1-based record number (the header is 1). Blank lines count.
  final int number;
  final List<String> fields;

  /// True when a quoted field was still open at the end of the input.
  final bool unterminatedQuote;

  const CsvRecord(this.number, this.fields, {this.unterminatedQuote = false});

  bool get isBlank => fields.every((f) => f.trim().isEmpty);
}

/// Picks `,`, `;` or tab from the first line, whichever occurs most outside
/// quotes. Ties and no match fall back to a comma. A semicolon file is the
/// usual shape of a French-Canadian export that uses decimal commas.
String detectCsvDelimiter(String text) {
  final counts = <String, int>{',': 0, ';': 0, '\t': 0};
  var inQuotes = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (c == '"') {
      inQuotes = !inQuotes;
    } else if (!inQuotes && (c == '\n' || c == '\r')) {
      break;
    } else if (!inQuotes && counts.containsKey(c)) {
      counts[c] = counts[c]! + 1;
    }
  }
  var best = ',';
  for (final d in const [',', ';', '\t']) {
    if (counts[d]! > counts[best]!) best = d;
  }
  return best;
}

List<CsvRecord> tokenizeCsv(String text, {required String delimiter}) {
  assert(delimiter.length == 1);
  final records = <CsvRecord>[];
  var fields = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var fieldWasQuoted = false;
  var number = 1;
  var hasContent = false;

  void endField() {
    fields.add(field.toString());
    field.clear();
    fieldWasQuoted = false;
  }

  void endRecord({bool unterminated = false}) {
    endField();
    records.add(CsvRecord(number, fields, unterminatedQuote: unterminated));
    fields = <String>[];
    number++;
    hasContent = false;
  }

  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i += 2;
          continue;
        }
        inQuotes = false;
      } else {
        field.write(c);
      }
      i++;
      continue;
    }
    if (c == '"' && field.isEmpty && !fieldWasQuoted) {
      inQuotes = true;
      fieldWasQuoted = true;
      hasContent = true;
    } else if (c == delimiter) {
      endField();
      hasContent = true;
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      endRecord();
    } else {
      field.write(c);
      hasContent = true;
    }
    i++;
  }
  if (inQuotes) {
    endRecord(unterminated: true);
  } else if (hasContent || field.isNotEmpty) {
    endRecord();
  }
  return records;
}
