import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:finance_house/core/utils/extensions/date_time_extension.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:finance_house/features/wallet/presentation/widgets/transaction_filter_chips.dart';
import 'package:finance_house/features/wallet/presentation/widgets/transaction_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Presents grouped and filterable transaction history.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

/// Manages transaction history filters and refreshes.
class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  TransactionFilter _filter = TransactionFilter.all;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<WalletBloc>();
    if (bloc.state.transactionHistoryStatus == WalletLoadStatus.initial) {
      bloc.add(const LoadTransactionHistoryEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) =>
              !previous.isOnline && current.isOnline,
          listener: (context, state) {
            context.read<WalletBloc>().add(
              const RefreshTransactionHistoryEvent(),
            );
          },
          child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
            builder: (context, connectivityState) =>
                BlocBuilder<WalletBloc, WalletState>(
                  buildWhen: (previous, current) =>
                      previous.transactionHistoryStatus !=
                          current.transactionHistoryStatus ||
                      previous.transactions != current.transactions ||
                      previous.transactionHistoryFailure !=
                          current.transactionHistoryFailure ||
                      previous.transactionHistoryFromCache !=
                          current.transactionHistoryFromCache,
                  builder: (context, state) {
                    final isOffline = !connectivityState.isOnline;
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: KeyedSubtree(
                        key: ValueKey(_contentPhase(state)),
                        child: _buildContent(
                          context,
                          state,
                          isOffline: isOffline,
                        ),
                      ),
                    );
                  },
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WalletState state, {
    required bool isOffline,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);
    final isInitialLoading =
        state.transactionHistoryStatus == WalletLoadStatus.loading &&
        state.transactions.isEmpty;
    if (isInitialLoading) {
      return const CustomLoadingWidget(message: 'Loading history…');
    }

    if (state.transactionHistoryStatus == WalletLoadStatus.failure &&
        state.transactions.isEmpty) {
      return CustomErrorWidget(
        message:
            state.transactionHistoryFailure?.message ??
            'Unable to load transaction history.',
        onRetry: () =>
            context.read<WalletBloc>().add(const LoadTransactionHistoryEvent()),
      );
    }

    final filtered = _filteredTransactions(state.transactions);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: RefreshIndicator(
          onRefresh: () async {
            final bloc = context.read<WalletBloc>();
            if (bloc.state.transactionHistoryStatus ==
                WalletLoadStatus.loading) {
              await bloc.stream.firstWhere(
                (state) =>
                    state.transactionHistoryStatus != WalletLoadStatus.loading,
              );
              return;
            }
            bloc.add(const RefreshTransactionHistoryEvent());
            await bloc.stream.firstWhere(
              (value) =>
                  value.transactionHistoryStatus != WalletLoadStatus.loading,
            );
          },
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              8,
              horizontalPadding,
              32,
            ),
            children: [
              _Header(
                showBackButton: GoRouter.maybeOf(context)?.canPop() ?? false,
                onBack: () => _handleBack(context),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: isOffline
                    ? const Padding(
                        key: ValueKey('history-offline'),
                        padding: EdgeInsets.only(top: 12),
                        child: CustomStatusBannerWidget(
                          icon: Icons.cloud_off_outlined,
                          message: 'You are offline. Showing your latest saved history.',
                        ),
                      )
                    : const SizedBox(
                        key: ValueKey('history-online'),
                        height: 0,
                      ),
              ),
              const SizedBox(height: 16),
              TransactionFilterChips(
                selected: _filter,
                transactions: state.transactions,
                onSelected: (filter) => setState(() => _filter = filter),
              ),
              if (state.transactionHistoryFromCache) ...[
                const SizedBox(height: 12),
                Text(
                  'Showing saved history. Pull to refresh when online.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
              if (!isOffline &&
                  state.transactionHistoryStatus ==
                      WalletLoadStatus.failure) ...[
                const SizedBox(height: 12),
                Text(
                  state.transactionHistoryFailure?.message ??
                      'Couldn’t refresh history.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: 20),
              if (filtered.isEmpty)
                const CustomEmptyWidget(
                  icon: Icons.history,
                  title: 'No transactions yet',
                  description: 'Your completed top-ups will appear here.',
                )
              else
                ..._groupedTransactions(filtered).entries.map(
                  (entry) => _TransactionGroup(
                    title: entry.key,
                    transactions: entry.value,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      context.pop();
      return;
    }
    context.read<LandingCubit>().changeTab(0);
  }

  String _contentPhase(WalletState state) {
    if (state.transactionHistoryStatus == WalletLoadStatus.loading &&
        state.transactions.isEmpty) {
      return 'loading';
    }
    if (state.transactionHistoryStatus == WalletLoadStatus.failure &&
        state.transactions.isEmpty) {
      return 'error';
    }
    if (state.transactions.isEmpty) return 'empty';
    return 'ready';
  }

  List<Transaction> _filteredTransactions(List<Transaction> transactions) {
    final filtered = switch (_filter) {
      TransactionFilter.all => transactions,
      TransactionFilter.successful =>
        transactions
            .where((item) => item.status == TransactionStatus.successful)
            .toList(),
      TransactionFilter.failed =>
        transactions
            .where((item) => item.status == TransactionStatus.failed)
            .toList(),
    };
    return [...filtered]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Map<String, List<Transaction>> _groupedTransactions(
    List<Transaction> transactions,
  ) {
    final groups = <String, List<Transaction>>{};
    for (final transaction in transactions) {
      final key = DateTime(
        transaction.createdAt.year,
        transaction.createdAt.month,
      );
      final title = key.toFormattedDate(pattern: 'MMMM yyyy');
      groups.putIfAbsent(title, () => []).add(transaction);
    }
    return groups;
  }
}

/// Renders the transaction history header.
class _Header extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback onBack;

  const _Header({required this.showBackButton, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBackButton) ...[
          IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          const SizedBox(width: 4),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your activity',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
            Text(
              'Transaction history',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ],
    );
  }
}

/// Renders one grouped transaction section.
class _TransactionGroup extends StatelessWidget {
  final String title;
  final List<Transaction> transactions;

  const _TransactionGroup({required this.title, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppColors.muted),
          ),
        ),
        Column(
          children: [
            for (var index = 0; index < transactions.length; index++) ...[
              TransactionTile(transaction: transactions[index]),
              if (index < transactions.length - 1) const Divider(height: 1),
            ],
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
