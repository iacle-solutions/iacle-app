/// Read-only accounting data model shared by every accounting connector.
///
/// Money is held as integer cents so GST (TPS) and QST (TVQ) amounts never
/// pick up floating point error. Nothing here can be sent or posted anywhere.
library;

import 'package:flutter/foundation.dart';

/// One account of the chart of accounts.
@immutable
class AccountingAccount {
  final String code;

  /// Empty when the source does not carry account names.
  final String name;

  const AccountingAccount({required this.code, this.name = ''});

  @override
  bool operator ==(Object other) =>
      other is AccountingAccount && other.code == code && other.name == name;

  @override
  int get hashCode => Object.hash(code, name);

  @override
  String toString() => 'AccountingAccount($code, $name)';
}

/// One journal line with its sales-tax amounts.
///
/// [gstCents] is the federal GST (TPS) and [qstCents] the Quebec QST (TVQ)
/// recorded on this line. Both are zero when the line carries no tax.
@immutable
class AccountingTransaction {
  /// Calendar date only; the time of day is always midnight and carries no
  /// meaning.
  final DateTime date;

  /// Journal entry or document reference; empty when the source has none.
  final String reference;
  final String description;
  final String accountCode;
  final int debitCents;
  final int creditCents;
  final int gstCents;
  final int qstCents;

  const AccountingTransaction({
    required this.date,
    this.reference = '',
    this.description = '',
    required this.accountCode,
    this.debitCents = 0,
    this.creditCents = 0,
    this.gstCents = 0,
    this.qstCents = 0,
  });

  @override
  bool operator ==(Object other) =>
      other is AccountingTransaction &&
      other.date == date &&
      other.reference == reference &&
      other.description == description &&
      other.accountCode == accountCode &&
      other.debitCents == debitCents &&
      other.creditCents == creditCents &&
      other.gstCents == gstCents &&
      other.qstCents == qstCents;

  @override
  int get hashCode => Object.hash(
    date,
    reference,
    description,
    accountCode,
    debitCents,
    creditCents,
    gstCents,
    qstCents,
  );
}

/// Machine-readable reasons an import or a single row was rejected.
///
/// The UI maps these to localised text; the code never embeds user-facing
/// prose.
enum AccountingCsvIssueCode {
  /// The file has no header row.
  emptyFile,

  /// A required column is absent from the header.
  missingColumn,

  /// A GST or QST column is absent and the import is not set to treat that
  /// as zero.
  missingTaxColumn,

  /// The same column appears twice in the header.
  duplicateColumn,

  /// A quoted field was never closed.
  unterminatedQuote,

  /// The row has more or fewer fields than the header.
  wrongFieldCount,

  /// The date is not a real calendar date in YYYY-MM-DD form.
  invalidDate,

  /// An amount could not be read as a number with at most two decimals.
  invalidAmount,

  /// A lone separator followed by three digits (for example 1,234): it could
  /// be a thousands separator or a decimal comma, so the row is refused.
  ambiguousAmount,

  /// The account code is empty.
  missingAccountCode,

  /// Debit and credit are both non-zero, or one of them is negative.
  invalidDebitCredit,
}

/// A problem found while reading a CSV file. Never silently dropped.
@immutable
class AccountingCsvIssue {
  final AccountingCsvIssueCode code;

  /// Record number with the header as row 1, or null for a file-level issue
  /// (header problems). Blank lines count, so the number matches the row in a
  /// spreadsheet unless a quoted field spans several lines.
  final int? rowNumber;

  /// Header name of the offending column (normalised), when one applies.
  final String? column;

  /// The offending raw value, when one applies.
  final String? value;

  const AccountingCsvIssue({
    required this.code,
    this.rowNumber,
    this.column,
    this.value,
  });

  @override
  String toString() =>
      'AccountingCsvIssue(${code.name}, row: $rowNumber, column: $column)';
}
