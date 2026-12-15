import 'package:equatable/equatable.dart';

/// Defines wallet state-management events.
abstract class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => const [];
}

/// Requests the wallet balance and limits.
class LoadWalletEvent extends WalletEvent {
  const LoadWalletEvent();
}

/// Requests fresh wallet balance and limits.
class RefreshWalletEvent extends WalletEvent {
  const RefreshWalletEvent();
}

/// Requests the initial transaction history.
class LoadTransactionHistoryEvent extends WalletEvent {
  const LoadTransactionHistoryEvent();
}

/// Requests fresh transaction history.
class RefreshTransactionHistoryEvent extends WalletEvent {
  const RefreshTransactionHistoryEvent();
}

/// Requests the next transaction history page.
class LoadMoreTransactionHistoryEvent extends WalletEvent {
  const LoadMoreTransactionHistoryEvent();
}
