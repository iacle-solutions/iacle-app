import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pistisai/connectors/accounting/accounting_connector.dart';
import 'package:pistisai/connectors/accounting/accounting_csv_import_service.dart';
import 'package:pistisai/connectors/accounting/accounting_models.dart';
import 'package:pistisai/connectors/accounting/csv_accounting_connector.dart';
import 'package:pistisai/connectors/accounting/csv_tokenizer.dart';
import 'package:pistisai/connectors/accounting/money_parser.dart';
import 'package:pistisai/connectors/connector_models.dart';

String fixture(String name) =>
    File('test/connectors/accounting/fixtures/$name').readAsStringSync();

void main() {
  group('parseMoneyToCents', () {
    test('rejects text, empty, double signs and too many decimals', () {
      for (final bad in ['abc', '', '  ', '--5', '1.2.3.4', '5.999', '1,,2']) {
        expect(
          () => parseMoneyToCents(bad),
          throwsFormatException,
          reason: bad,
        );
      }
    });

    test('refuses a lone separator followed by three digits as ambiguous', () {
      expect(
        () => parseMoneyToCents('1,234'),
        throwsA(isA<AmbiguousAmountException>()),
      );
      expect(
        () => parseMoneyToCents('1.234'),
        throwsA(isA<AmbiguousAmountException>()),
      );
    });

    test('rejects badly grouped thousands', () {
      expect(() => parseMoneyToCents('1,23,456.00'), throwsFormatException);
      expect(() => parseMoneyToCents('1234,567.00'), throwsFormatException);
    });

    test('reads dot and comma decimals', () {
      expect(parseMoneyToCents('12.34'), 1234);
      expect(parseMoneyToCents('12,34'), 1234);
      expect(parseMoneyToCents('12,5'), 1250);
      expect(parseMoneyToCents('7'), 700);
      expect(parseMoneyToCents('0,05'), 5);
    });

    test('reads thousands separators and signs', () {
      expect(parseMoneyToCents('1,234.56'), 123456);
      expect(parseMoneyToCents('1.234,56'), 123456);
      expect(parseMoneyToCents('1 234,56'), 123456);
      expect(parseMoneyToCents('1 234,56'), 123456);
      expect(parseMoneyToCents('1,234,567'), 123456700);
      expect(parseMoneyToCents('-5.00'), -500);
      expect(parseMoneyToCents(r'$5.00'), 500);
      expect(parseMoneyToCents('0.1'), 10);
    });
  });

  group('tokenizeCsv', () {
    test('handles quotes, doubled quotes, CRLF and quoted newlines', () {
      final records = tokenizeCsv(
        'a,b\r\n"x,y","he said ""hi"""\r\n"l1\nl2",z',
        delimiter: ',',
      );
      expect(records.map((r) => r.fields).toList(), [
        ['a', 'b'],
        ['x,y', 'he said "hi"'],
        ['l1\nl2', 'z'],
      ]);
      expect(records.map((r) => r.number).toList(), [1, 2, 3]);
    });

    test('flags an unterminated quote', () {
      final records = tokenizeCsv('a,b\n"open,1', delimiter: ',');
      expect(records.last.unterminatedQuote, isTrue);
    });

    test('detects the delimiter outside quotes', () {
      expect(detectCsvDelimiter('a;b;c\n1,2,3'), ';');
      expect(detectCsvDelimiter('"a;b;c",d\n'), ',');
      expect(detectCsvDelimiter('a\tb\tc'), '\t');
    });
  });

  group('CsvAccountingConnector.parse: file-level failures', () {
    test('an empty file is unusable', () {
      final result = CsvAccountingConnector.parse('  \n');
      expect(result.isUsable, isFalse);
      expect(result.issues.single.code, AccountingCsvIssueCode.emptyFile);
    });

    test('a missing required column names the column', () {
      final result = CsvAccountingConnector.parse(
        'date,debit,credit,gst,qst\n2026-01-01,1,,0,0',
      );
      expect(result.isUsable, isFalse);
      expect(result.issues.single.code, AccountingCsvIssueCode.missingColumn);
      expect(result.issues.single.column, 'account_code');
    });

    test('a missing GST/QST column is an error by default', () {
      final result = CsvAccountingConnector.parse(
        fixture('export_no_tax_columns.csv'),
      );
      expect(result.isUsable, isFalse);
      expect(result.issues.map((i) => '${i.code.name}:${i.column}'), [
        'missingTaxColumn:gst',
        'missingTaxColumn:qst',
      ]);
    });

    test('a duplicate column is reported', () {
      final result = CsvAccountingConnector.parse(
        'date,account_code,debit,credit,gst,tps,qst\n',
      );
      expect(result.issues.single.code, AccountingCsvIssueCode.duplicateColumn);
    });
  });

  group('CsvAccountingConnector.parse: malformed rows', () {
    late AccountingCsvImport result;
    setUp(() {
      result = CsvAccountingConnector.parse(fixture('export_malformed.csv'));
    });

    test('every bad row is reported with its row number, none dropped', () {
      expect(result.isUsable, isTrue);
      expect(result.isComplete, isFalse);
      expect(result.issues.map((i) => '${i.rowNumber}:${i.code.name}'), [
        '3:invalidDate',
        '4:missingAccountCode',
        '5:invalidAmount',
        '6:wrongFieldCount',
        '8:invalidDebitCredit',
        '9:wrongFieldCount',
        '10:ambiguousAmount',
      ]);
      // Row 7 is blank: skipped, but counted so the numbers above line up.
      expect(result.rowsRead, 9);
    });

    test('good rows stay available and counts add up', () async {
      final txs = await result.connector!.listTransactions();
      expect(txs.map((t) => t.accountCode), ['6100', '6200']);
      expect(txs.length + result.issues.length, result.rowsRead);
    });

    test('an unterminated quote is a row issue', () {
      final r = CsvAccountingConnector.parse(
        'date,account_code,debit,credit,gst,qst\n2026-01-01,"6100,1,,0,0',
      );
      expect(r.issues.single.code, AccountingCsvIssueCode.unterminatedQuote);
      expect(r.issues.single.rowNumber, 2);
    });

    test('a non-numeric tax cell is a row error, not zero', () {
      final r = CsvAccountingConnector.parse(
        'date,account_code,debit,credit,gst,qst\n2026-01-01,6100,1,,x,0',
      );
      expect(r.issues.single.code, AccountingCsvIssueCode.invalidAmount);
      expect(r.issues.single.column, 'gst');
    });
  });

  group('CsvAccountingConnector: happy path', () {
    test('dot decimals, quoted fields, GST and QST per line', () async {
      final result = CsvAccountingConnector.parse(fixture('export_dot.csv'));
      expect(result.isComplete, isTrue);
      final txs = await result.connector!.listTransactions();
      expect(txs, hasLength(4));

      expect(txs[0].description, 'Office supplies, paper and ink');
      expect(txs[0].debitCents, 10000);
      expect(txs[0].gstCents, 500);
      expect(txs[0].qstCents, 998);
      expect(txs[1].creditCents, 11498);
      expect(txs[1].gstCents, 0);
      expect(txs[2].description, 'Consulting "Phase 1"');
      expect(txs[2].creditCents, 100000);
      expect(txs[2].gstCents, 5000);
      expect(txs[2].qstCents, 9975);
      expect(txs[3].description, 'Multi-line\ndescription');
      expect(txs[3].date, DateTime(2026, 3, 10));
    });

    test('semicolons, decimal commas and TPS/TVQ headers', () async {
      final result = CsvAccountingConnector.parse(
        fixture('export_comma_decimal.csv'),
      );
      expect(result.isComplete, isTrue);
      final txs = await result.connector!.listTransactions();
      expect(txs[0].debitCents, 10000);
      expect(txs[0].gstCents, 500);
      expect(txs[0].qstCents, 998);
      expect(txs[2].creditCents, 100000);
      expect(txs[2].qstCents, 9975);
    });

    test('dot and comma exports of the same data are equal', () async {
      final dot = CsvAccountingConnector.parse(fixture('export_dot.csv'));
      final comma = CsvAccountingConnector.parse(
        fixture('export_comma_decimal.csv'),
      );
      final a = await dot.connector!.listTransactions();
      final b = await comma.connector!.listTransactions();
      for (var i = 0; i < 3; i++) {
        expect(a[i].debitCents, b[i].debitCents);
        expect(a[i].creditCents, b[i].creditCents);
        expect(a[i].gstCents, b[i].gstCents);
        expect(a[i].qstCents, b[i].qstCents);
      }
    });

    test('a BOM and mixed-case spaced headers are accepted', () {
      final r = CsvAccountingConnector.parse(
        '﻿ Date ,Account Code,DEBIT,Credit,GST,QST\n'
        '2026-01-01,6100,1.00,,0.05,0.10',
      );
      expect(r.isComplete, isTrue);
    });

    test('accounts come from the lines, sorted, with names', () async {
      final r = CsvAccountingConnector.parse(fixture('export_dot.csv'));
      expect(await r.connector!.listAccounts(), const [
        AccountingAccount(code: '1000', name: 'Bank'),
        AccountingAccount(code: '4000', name: 'Revenue'),
        AccountingAccount(code: '6100', name: 'Office expenses'),
        AccountingAccount(code: '6200', name: 'Software'),
      ]);
    });

    test('date range is inclusive on both ends and open when null', () async {
      final c = CsvAccountingConnector.parse(fixture('export_dot.csv'))
          .connector!;
      final jan = await c.listTransactions(
        from: DateTime(2026, 1, 15),
        to: DateTime(2026, 2, 3, 23, 59),
      );
      expect(jan, hasLength(3));
      expect(
        await c.listTransactions(from: DateTime(2026, 2, 4)),
        hasLength(1),
      );
      expect(await c.listTransactions(to: DateTime(2026, 1, 14)), isEmpty);
    });
  });

  group('missing tax column, treatAsZero policy', () {
    test('imports with zero GST and QST on every line', () async {
      final r = CsvAccountingConnector.parse(
        fixture('export_no_tax_columns.csv'),
        missingTaxColumn: MissingTaxColumnPolicy.treatAsZero,
      );
      expect(r.isComplete, isTrue);
      final txs = await r.connector!.listTransactions();
      expect(txs.map((t) => t.gstCents + t.qstCents), [0, 0]);
    });

    test('blank cells in a present tax column are zero', () async {
      final r = CsvAccountingConnector.parse(
        'date,account_code,debit,credit,gst,qst\n2026-01-01,6100,1.00,,,',
      );
      final txs = await r.connector!.listTransactions();
      expect(txs.single.gstCents, 0);
      expect(txs.single.qstCents, 0);
    });
  });

  group('read-only contract', () {
    test('the connector is read access and has no send or write scope', () {
      final c = CsvAccountingConnector.parse(fixture('export_dot.csv'))
          .connector!;
      expect(c, isA<AccountingConnector>());
      expect(c.access, ConnectorAccess.read);
      expect(c.providerId, 'accounting-csv');
    });

    test('returned lists cannot be used to change the import', () async {
      final c = CsvAccountingConnector.parse(fixture('export_dot.csv'))
          .connector!;
      final txs = await c.listTransactions();
      expect(() => txs.clear(), throwsUnsupportedError);
      expect(await c.listTransactions(), hasLength(4));
    });

    test('the service wraps the parser and keeps the default error policy', () {
      const service = AccountingCsvImportService();
      expect(
        service.import(fixture('export_no_tax_columns.csv')).isUsable,
        isFalse,
      );
      expect(
        service
            .import(
              fixture('export_no_tax_columns.csv'),
              missingTaxColumn: MissingTaxColumnPolicy.treatAsZero,
            )
            .isUsable,
        isTrue,
      );
    });
  });
}
