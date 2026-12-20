import '../connector_models.dart';
import 'accounting_models.dart';

/// Read-only view of one accounting source.
///
/// The interface has no method that writes, posts or sends. A connector that
/// would send data out of the device is a different kind of connector and
/// must pass the approval gate; none exists here. Implementations must not
/// open network connections unless that is their documented purpose and the
/// person has opted in.
abstract class AccountingConnector {
  /// Stable provider id, matching the Connector Center catalog id.
  String get providerId;

  /// Always [ConnectorAccess.read] for an accounting connector.
  ConnectorAccess get access;

  /// The chart of accounts, ordered by code.
  Future<List<AccountingAccount>> listAccounts();

  /// Journal lines dated from [from] to [to], both inclusive and compared by
  /// calendar date. Either bound may be null for an open range. Lines keep
  /// their source order.
  Future<List<AccountingTransaction>> listTransactions({
    DateTime? from,
    DateTime? to,
  });
}
