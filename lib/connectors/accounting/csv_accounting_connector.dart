/// Reference accounting connector: reads a CSV export the person supplies.
///
/// No network, no credentials, no writes. The text comes from the caller
/// (a file the person picked); this class never reads a path itself.
///
/// Column mapping (header names are matched case-insensitively after
/// trimming; spaces and hyphens count as underscores; a leading BOM is
/// ignored):
///
/// | Meaning              | Accepted headers                       | Required |
/// |----------------------|----------------------------------------|----------|
/// | Date (YYYY-MM-DD)    | `date`                                 | yes      |
/// | Entry reference      | `reference`, `entry_id`, `entry`       | no       |
/// | Description          | `description`, `memo`                  | no       |
/// | Account code         | `account_code`, `account`              | yes      |
/// | Account name         | `account_name`                         | no       |
/// | Debit amount         | `debit`                                | yes      |
/// | Credit amount        | `credit`                               | yes      |
/// | GST (TPS) amount     | `gst`, `tps`                           | see below|
/// | QST (TVQ) amount     | `qst`, `tvq`                           | see below|
///
/// Tax columns: if the GST or QST column is absent from the header, the
/// import fails with [AccountingCsvIssueCode.missingTaxColumn] unless the
/// caller sets [MissingTaxColumnPolicy.treatAsZero], which makes the amount
/// zero on every line. A blank cell in a present tax column is zero. A cell
/// that is not a number is a row error.
///
/// Delimiter: comma, semicolon or tab, detected from the header line. Decimal
/// mark: `.` or `,` (see `parseMoneyToCents`). Unknown extra columns are
/// ignored. Blank lines are skipped but still counted in row numbers.
///
/// Malformed rows are never dropped silently: each is reported in
/// [AccountingCsvImport.issues] with its row number (header = row 1) and the
/// well-formed rows stay available. Check [AccountingCsvImport.isComplete]
/// before treating totals as complete.
library;

import '../connector_models.dart';
import 'accounting_connector.dart';
import 'accounting_models.dart';
import 'csv_tokenizer.dart';
import 'money_parser.dart';

enum MissingTaxColumnPolicy {
  /// Refuse the file when a GST or QST column is absent (default).
  error,

  /// Treat the missing column as zero on every line.
  treatAsZero,
}

class AccountingCsvImport {
  final CsvAccountingConnector? connector;
  final List<AccountingCsvIssue> issues;
  final int rowsRead;

  const AccountingCsvImport({
    required this.connector,
    required this.issues,
    required this.rowsRead,
  });

  /// False when the file could not be used at all (header-level problem).
  bool get isUsable => connector != null;

  /// True when the file was usable and no row or header issue was found.
  bool get isComplete => isUsable && issues.isEmpty;
}

class CsvAccountingConnector implements AccountingConnector {
  static const providerIdValue = 'accounting-csv';

  final List<AccountingAccount> _accounts;
  final List<AccountingTransaction> _transactions;

  CsvAccountingConnector._(this._accounts, this._transactions);

  /// Parses [csvText]. Never throws for bad content; see the result.
  static AccountingCsvImport parse(
    String csvText, {
    MissingTaxColumnPolicy missingTaxColumn = MissingTaxColumnPolicy.error,
    String? delimiter,
  }) {
    final text = csvText.startsWith('﻿') ? csvText.substring(1) : csvText;
    final records = tokenizeCsv(
      text,
      delimiter: delimiter ?? detectCsvDelimiter(text),
    );
    if (records.isEmpty || records.first.isBlank) {
      return const AccountingCsvImport(
        connector: null,
        issues: [AccountingCsvIssue(code: AccountingCsvIssueCode.emptyFile)],
        rowsRead: 0,
      );
    }

    final header = records.first;
    final fileIssues = <AccountingCsvIssue>[];
    final columns = <String, int>{};
    final seen = <String>{};
    for (var i = 0; i < header.fields.length; i++) {
      final name = _normalise(header.fields[i]);
      final key = _headerAliases[name];
      if (key == null) continue;
      if (!seen.add(key)) {
        fileIssues.add(
          AccountingCsvIssue(
            code: AccountingCsvIssueCode.duplicateColumn,
            rowNumber: 1,
            column: key,
          ),
        );
        continue;
      }
      columns[key] = i;
    }
    for (final key in const ['date', 'account_code', 'debit', 'credit']) {
      if (!columns.containsKey(key)) {
        fileIssues.add(
          AccountingCsvIssue(
            code: AccountingCsvIssueCode.missingColumn,
            column: key,
          ),
        );
      }
    }
    if (missingTaxColumn == MissingTaxColumnPolicy.error) {
      for (final key in const ['gst', 'qst']) {
        if (!columns.containsKey(key)) {
          fileIssues.add(
            AccountingCsvIssue(
              code: AccountingCsvIssueCode.missingTaxColumn,
              column: key,
            ),
          );
        }
      }
    }
    if (fileIssues.isNotEmpty) {
      return AccountingCsvImport(
        connector: null,
        issues: fileIssues,
        rowsRead: 0,
      );
    }

    final issues = <AccountingCsvIssue>[];
    final transactions = <AccountingTransaction>[];
    final names = <String, String>{};
    final codes = <String>{};
    var rowsRead = 0;

    for (final record in records.skip(1)) {
      if (record.isBlank && !record.unterminatedQuote) continue;
      rowsRead++;
      final n = record.number;
      void fail(AccountingCsvIssueCode code, {String? column, String? value}) {
        issues.add(
          AccountingCsvIssue(
            code: code,
            rowNumber: n,
            column: column,
            value: value,
          ),
        );
      }

      if (record.unterminatedQuote) {
        fail(AccountingCsvIssueCode.unterminatedQuote);
        continue;
      }
      if (record.fields.length != header.fields.length) {
        fail(
          AccountingCsvIssueCode.wrongFieldCount,
          value: '${record.fields.length}',
        );
        continue;
      }
      String cell(String key) {
        final idx = columns[key];
        return idx == null ? '' : record.fields[idx].trim();
      }

      final date = _parseDate(cell('date'));
      if (date == null) {
        fail(
          AccountingCsvIssueCode.invalidDate,
          column: 'date',
          value: cell('date'),
        );
        continue;
      }
      final code = cell('account_code');
      if (code.isEmpty) {
        fail(AccountingCsvIssueCode.missingAccountCode, column: 'account_code');
        continue;
      }

      final amounts = <String, int>{};
      var rowOk = true;
      for (final key in const ['debit', 'credit', 'gst', 'qst']) {
        final raw = cell(key);
        if (raw.isEmpty) {
          amounts[key] = 0;
          continue;
        }
        try {
          amounts[key] = parseMoneyToCents(raw);
        } on AmbiguousAmountException {
          fail(AccountingCsvIssueCode.ambiguousAmount, column: key, value: raw);
          rowOk = false;
          break;
        } on FormatException {
          fail(AccountingCsvIssueCode.invalidAmount, column: key, value: raw);
          rowOk = false;
          break;
        }
      }
      if (!rowOk) continue;

      final debit = amounts['debit']!;
      final credit = amounts['credit']!;
      if (debit < 0 || credit < 0 || (debit != 0 && credit != 0)) {
        fail(AccountingCsvIssueCode.invalidDebitCredit);
        continue;
      }

      transactions.add(
        AccountingTransaction(
          date: date,
          reference: cell('reference'),
          description: cell('description'),
          accountCode: code,
          debitCents: debit,
          creditCents: credit,
          gstCents: amounts['gst']!,
          qstCents: amounts['qst']!,
        ),
      );
      codes.add(code);
      final name = cell('account_name');
      if (name.isNotEmpty) names.putIfAbsent(code, () => name);
    }

    final sortedCodes = codes.toList()..sort();
    final accounts = [
      for (final c in sortedCodes)
        AccountingAccount(code: c, name: names[c] ?? ''),
    ];
    return AccountingCsvImport(
      connector: CsvAccountingConnector._(accounts, transactions),
      issues: issues,
      rowsRead: rowsRead,
    );
  }

  @override
  String get providerId => providerIdValue;

  @override
  ConnectorAccess get access => ConnectorAccess.read;

  @override
  Future<List<AccountingAccount>> listAccounts() async =>
      List.unmodifiable(_accounts);

  @override
  Future<List<AccountingTransaction>> listTransactions({
    DateTime? from,
    DateTime? to,
  }) async {
    final lo = from == null ? null : DateTime(from.year, from.month, from.day);
    final hi = to == null ? null : DateTime(to.year, to.month, to.day);
    return List.unmodifiable(
      _transactions.where((t) {
        if (lo != null && t.date.isBefore(lo)) return false;
        if (hi != null && t.date.isAfter(hi)) return false;
        return true;
      }),
    );
  }
}

const Map<String, String> _headerAliases = {
  'date': 'date',
  'reference': 'reference',
  'entry_id': 'reference',
  'entry': 'reference',
  'description': 'description',
  'memo': 'description',
  'account_code': 'account_code',
  'account': 'account_code',
  'account_name': 'account_name',
  'debit': 'debit',
  'credit': 'credit',
  'gst': 'gst',
  'tps': 'gst',
  'qst': 'qst',
  'tvq': 'qst',
};

String _normalise(String header) =>
    header.trim().toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '_');

DateTime? _parseDate(String s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  return dt;
}
