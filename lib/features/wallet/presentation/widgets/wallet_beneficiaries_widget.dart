import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the wallet beneficiary preview.
class WalletBeneficiariesWidget extends StatelessWidget {
  final List<Beneficiary> beneficiaries;
  final VoidCallback onViewAll;
  final VoidCallback onAddBeneficiary;

  const WalletBeneficiariesWidget({
    super.key,
    required this.beneficiaries,
    required this.onViewAll,
    required this.onAddBeneficiary,
  });

  @override
  Widget build(BuildContext context) {
    final hasBeneficiaries = beneficiaries.isNotEmpty;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Beneficiaries',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(onPressed: onViewAll, child: const Text('View all')),
          ],
        ),
        Card(
          child: hasBeneficiaries
              ? Column(
                  children: beneficiaries
                      .take(2)
                      .map(
                        (beneficiary) =>
                            _BeneficiaryPreviewTile(beneficiary: beneficiary),
                      )
                      .toList(),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 190),
                  child: CustomEmptyWidget(
                    icon: Icons.people_outline,
                    title: 'No beneficiaries yet',
                    description: 'Add a beneficiary to start a top-up.',
                    actionLabel: 'Add beneficiary',
                    onAction: onAddBeneficiary,
                  ),
                ),
        ),
      ],
    );
  }
}

/// Renders one beneficiary preview item.
class _BeneficiaryPreviewTile extends StatelessWidget {
  final Beneficiary beneficiary;

  const _BeneficiaryPreviewTile({required this.beneficiary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: beneficiary.name.hashCode.isEven
                ? AppColors.primarySoft
                : AppColors.dangerSoft,
            child: Text(
              beneficiary.name.initials,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: AppColors.primaryDeep),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  beneficiary.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  beneficiary.phoneNumber.toUaePhone(),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                beneficiary.monthlyUsageFils.toCurrency(),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Text(
                'this month',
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
