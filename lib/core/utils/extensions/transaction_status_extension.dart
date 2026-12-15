import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:material_ui/material_ui.dart';

/// Provides presentation values for wallet transaction statuses.
extension TransactionStatusExtension on TransactionStatus {
  Color get backgroundColor => switch (this) {
    TransactionStatus.successful => AppColors.successSoft,
    TransactionStatus.failed => AppColors.dangerSoft,
    TransactionStatus.pending => AppColors.warningSoft,
  };

  Color get color => switch (this) {
    TransactionStatus.successful => AppColors.success,
    TransactionStatus.failed => AppColors.danger,
    TransactionStatus.pending => AppColors.warning,
  };

  String get description => switch (this) {
    TransactionStatus.successful => 'The transaction was completed.',
    TransactionStatus.failed => 'No funds were deducted.',
    TransactionStatus.pending => 'No confirmed deduction yet.',
  };

  IconData get icon => switch (this) {
    TransactionStatus.successful => Icons.check_circle_outline,
    TransactionStatus.failed => Icons.close,
    TransactionStatus.pending => Icons.schedule,
  };

  bool get isSuccessful => this == TransactionStatus.successful;

  String get label => switch (this) {
    TransactionStatus.successful => 'Successful',
    TransactionStatus.failed => 'Failed · no deduction',
    TransactionStatus.pending => 'Pending · no confirmed deduction',
  };

  String get title => switch (this) {
    TransactionStatus.successful => 'Successful',
    TransactionStatus.failed => 'Failed',
    TransactionStatus.pending => 'Pending',
  };
}
