import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the wallet balance and verification status.
class WalletBalanceCard extends StatefulWidget {
  final WalletBalance balance;
  final bool isRefreshing;
  final VoidCallback onRefresh;

  const WalletBalanceCard({
    super.key,
    required this.balance,
    required this.isRefreshing,
    required this.onRefresh,
  });

  @override
  State<WalletBalanceCard> createState() => _WalletBalanceCardState();
}

/// Manages local wallet balance visibility.
class _WalletBalanceCardState extends State<WalletBalanceCard> {
  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final balance = widget.balance;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final badge = Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      balance.isVerified ? Icons.verified : Icons.info_outline,
                      size: 14,
                      color: balance.isVerified
                          ? const Color(0xFFD8F5E4)
                          : AppColors.surface,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      balance.isVerified ? 'Verified' : 'Unverified',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: AppColors.surface),
                    ),
                  ],
                ),
              );
              final label = Text(
                'Available balance',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.surface.withValues(alpha: 0.7)),
              );
              if (constraints.maxWidth <
                  AppBreakpoints.balanceHeaderCompactWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [label, const SizedBox(height: 8), badge],
                );
              }
              return Row(
                children: [
                  Expanded(child: label),
                  badge,
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      key: ValueKey(_isBalanceVisible),
                      _isBalanceVisible
                          ? balance.balanceFils.toCurrency(
                              currency: balance.currency,
                            )
                          : '${balance.currency} ••••••',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.surface,
                            fontSize: 30,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => _isBalanceVisible = !_isBalanceVisible);
                },
                tooltip: 'Show or hide balance',
                color: AppColors.surface,
                icon: Icon(
                  _isBalanceVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              IconButton(
                onPressed: widget.isRefreshing ? null : widget.onRefresh,
                tooltip: 'Refresh balance',
                color: AppColors.surface,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: widget.isRefreshing
                      ? const SizedBox(
                          key: ValueKey('refreshing'),
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.surface,
                          ),
                        )
                      : const Icon(Icons.refresh, key: ValueKey('ready')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            balance.isFromCache
                ? 'Showing the latest saved snapshot'
                : 'Updated just now',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.surface.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
