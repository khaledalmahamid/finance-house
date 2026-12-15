import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the beneficiary picker and selected beneficiary card.
class TopUpBeneficiarySelector extends StatelessWidget {
  final Beneficiary? beneficiary;
  final bool enabled;
  final VoidCallback onChange;

  const TopUpBeneficiarySelector({
    super.key,
    required this.beneficiary,
    required this.enabled,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: beneficiary == null
          ? SizedBox(
              key: const ValueKey('no-beneficiary'),
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: enabled ? onChange : null,
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Choose a beneficiary'),
              ),
            )
          : Card(
              key: ValueKey(beneficiary!.id),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primarySoft,
                      child: Text(
                        beneficiary!.name.initials,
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
                            'Top up for',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                          Text(
                            beneficiary!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            beneficiary!.phoneNumber.toUaePhone(),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: enabled ? onChange : null,
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
