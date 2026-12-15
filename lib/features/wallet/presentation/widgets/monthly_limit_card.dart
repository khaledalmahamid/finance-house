import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/core/utils/extensions/date_time_extension.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:material_ui/material_ui.dart';

/// Renders monthly top-up usage and allowance.
class MonthlyLimitCard extends StatelessWidget {
  final MonthlyLimit monthlyLimit;

  const MonthlyLimitCard({super.key, required this.monthlyLimit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THIS MONTH',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Top-up usage',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Text(
                '${monthlyLimit.usedFils.toCurrency(currency: monthlyLimit.currency)} ',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppColors.primaryDeep),
              ),
              Text(
                'of ${monthlyLimit.totalLimitFils.toCurrency(includeCurrency: false)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(value: monthlyLimit.usageProgress),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${monthlyLimit.remainingFils.toCurrency(currency: monthlyLimit.currency)} remaining',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ),
              Text(
                'Resets ${monthlyLimit.resetDate.toFormattedDate()}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
