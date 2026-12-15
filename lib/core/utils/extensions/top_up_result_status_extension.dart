import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:material_ui/material_ui.dart';

/// Provides presentation values for top-up result statuses.
extension TopUpResultStatusExtension on TopUpResultStatus {
  Color get backgroundColor => switch (this) {
    TopUpResultStatus.successful => AppColors.successSoft,
    TopUpResultStatus.failed => AppColors.dangerSoft,
    TopUpResultStatus.pending => AppColors.warningSoft,
  };

  Color get color => switch (this) {
    TopUpResultStatus.successful => AppColors.success,
    TopUpResultStatus.failed => AppColors.danger,
    TopUpResultStatus.pending => AppColors.warning,
  };

  String get description => switch (this) {
    TopUpResultStatus.successful => 'is all topped up.',
    TopUpResultStatus.failed => 'No funds were deducted.',
    TopUpResultStatus.pending => 'We’re checking the result.',
  };

  String descriptionFor(String beneficiaryName) {
    return switch (this) {
      TopUpResultStatus.successful =>
        '${beneficiaryName.firstName} $description',
      TopUpResultStatus.failed => description,
      TopUpResultStatus.pending => description,
    };
  }

  IconData get icon => switch (this) {
    TopUpResultStatus.successful => Icons.check_circle_outline,
    TopUpResultStatus.failed => Icons.cancel_outlined,
    TopUpResultStatus.pending => Icons.schedule_outlined,
  };

  bool get isPending => this == TopUpResultStatus.pending;

  bool get isSuccessful => this == TopUpResultStatus.successful;

  String get label => switch (this) {
    TopUpResultStatus.successful => 'Successful',
    TopUpResultStatus.failed => 'Failed',
    TopUpResultStatus.pending => 'Pending',
  };

  String get title => switch (this) {
    TopUpResultStatus.successful => 'Top-up complete',
    TopUpResultStatus.failed => 'Top-up failed',
    TopUpResultStatus.pending => 'Verifying transaction',
  };
}
