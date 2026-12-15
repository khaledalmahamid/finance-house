import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a beneficiary summary and available actions.
class BeneficiaryCard extends StatelessWidget {
  final Beneficiary beneficiary;
  final VoidCallback onTopUp;
  final VoidCallback onRemove;
  final bool isRemoving;

  const BeneficiaryCard({
    super.key,
    required this.beneficiary,
    required this.onTopUp,
    required this.onRemove,
    this.isRemoving = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _avatarColor,
                  child: Text(
                    beneficiary.name.initials,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: AppColors.primaryDeep),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        beneficiary.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        beneficiary.phoneNumber.toUaePhone(),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: isRemoving ? null : onRemove,
                  tooltip: 'Remove beneficiary',
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.danger,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Monthly usage',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  beneficiary.monthlyUsageFils.toCurrency(),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                Text(
                  '${beneficiary.remainingAllowanceFils.toCurrency()} remaining',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: beneficiary.monthlyUsageProgress,
                minHeight: 5,
                backgroundColor: AppColors.line,
              ),
            ),
            const SizedBox(height: 12),
            CustomButtonWidget(
              width: double.infinity,
              label: 'Top up',
              variant: CustomButtonVariant.secondary,
              onPressed: onTopUp,
            ),
          ],
        ),
      ),
    );
  }

  Color get _avatarColor {
    return beneficiary.name.hashCode.isEven
        ? AppColors.primarySoft
        : AppColors.dangerSoft;
  }
}
