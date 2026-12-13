import 'csv_accounting_connector.dart';

/// Registered in the service locator. Turns CSV text the person supplied
/// into a read-only connector plus a report of every problem found.
///
/// Stateless: it holds no file handle, no credential and no network client.
class AccountingCsvImportService {
  const AccountingCsvImportService();

  AccountingCsvImport import(
    String csvText, {
    MissingTaxColumnPolicy missingTaxColumn = MissingTaxColumnPolicy.error,
  }) =>
      CsvAccountingConnector.parse(csvText, missingTaxColumn: missingTaxColumn);
}
