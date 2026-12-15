import 'package:finance_house/core/constants/app_assets.dart';
import 'package:finance_house/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the Finance House wallet greeting header.
class WalletHeaderWidget extends StatelessWidget {
  static const userName = 'Khaled Almahamid';

  const WalletHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label: 'Finance House',
              child: Image.asset(
                AppAssets.financeHouseLogo,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'FINANCE HOUSE',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: AppColors.primaryDeep, letterSpacing: 0.7),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Good morning',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 3),
        Text(userName, style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}
