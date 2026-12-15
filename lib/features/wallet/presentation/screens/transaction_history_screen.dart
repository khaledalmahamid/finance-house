import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/enums/content_phase.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/core/utils/extensions/date_time_extension.dart';
import 'package:finance_house/core/widgets/custom_connectivity_banner_widget.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_paginated_list_widget.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:finance_house/features/wallet/presentation/widgets/transaction_history_header.dart';
import 'package:finance_house/features/wallet/presentation/widgets/transaction_history_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the paginated transaction history.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

/// Loads transaction pages and coordinates history navigation.
class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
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
        child: BlocBuilder<WalletBloc, WalletState>(
          buildWhen: (previous, current) =>
              previous.transactionHistoryStatus !=
                  current.transactionHistoryStatus ||
              previous.transactions != current.transactions ||
              previous.transactionHistoryFailure !=
                  current.transactionHistoryFailure ||
              previous.transactionHistoryPaginationFailure !=
                  current.transactionHistoryPaginationFailure ||
              previous.transactionHistoryCurrentPage !=
                  current.transactionHistoryCurrentPage ||
              previous.transactionHistoryHasMore !=
                  current.transactionHistoryHasMore ||
              previous.isLoadingMoreTransactions !=
                  current.isLoadingMoreTransactions ||
              previous.transactionHistoryFromCache !=
                  current.transactionHistoryFromCache,
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey(state.transactionHistoryContentPhase),
                child: _buildContent(
                  context,
                  state,
                  state.transactionHistoryContentPhase,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WalletState state,
    ContentPhase phase,
  ) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);
    if (phase == ContentPhase.loading) {
      return const CustomLoadingWidget(message: 'Loading history…');
    }

    if (phase == ContentPhase.error) {
      return CustomErrorWidget(
        message:
            state.transactionHistoryFailure?.message ??
            'Unable to load transaction history.',
        onRetry: () =>
            context.read<WalletBloc>().add(const LoadTransactionHistoryEvent()),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: CustomPaginatedListWidget<Transaction>(
          items: state.transactions,
          itemBuilder: (context, transaction, index) => TransactionHistoryItem(
            transaction: transaction,
            monthTitle: _monthTitleFor(state.transactions, index),
          ),
          separatorBuilder: (context, index) => const Divider(height: 1),
          onLoadMore: () => context.read<WalletBloc>().add(
            const LoadMoreTransactionHistoryEvent(),
          ),
          onRefresh: _refreshHistory,
          hasMore: state.transactionHistoryHasMore,
          isLoadingMore: state.isLoadingMoreTransactions,
          paginationError: state.transactionHistoryPaginationFailure?.message,
          onRetryPagination: () => context.read<WalletBloc>().add(
            const LoadMoreTransactionHistoryEvent(),
          ),
          header: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              8,
              horizontalPadding,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TransactionHistoryHeader(
                  showBackButton: GoRouter.maybeOf(context)?.canPop() ?? false,
                  onBack: () => _handleBack(context),
                ),
                const CustomConnectivityBannerWidget(
                  message:
                      'You are offline. Showing your latest saved history.',
                  padding: EdgeInsets.only(top: 12),
                ),
                if (state.transactionHistoryFromCache) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Showing saved history. Pull to refresh when online.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ],
                if (state.transactionHistoryStatus ==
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
              ],
            ),
          ),
          emptyState: const CustomEmptyWidget(
            icon: Icons.history,
            title: 'No transactions yet',
            description: 'Your completed top-ups will appear here.',
          ),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            0,
            horizontalPadding,
            32,
          ),
        ),
      ),
    );
  }

  String? _monthTitleFor(List<Transaction> transactions, int index) {
    final transaction = transactions[index];
    if (index > 0) {
      final previous = transactions[index - 1];
      if (previous.createdAt.year == transaction.createdAt.year &&
          previous.createdAt.month == transaction.createdAt.month) {
        return null;
      }
    }
    return transaction.createdAt.toFormattedDate(pattern: 'MMMM yyyy');
  }

  Future<void> _refreshHistory() async {
    final bloc = context.read<WalletBloc>();
    if (bloc.state.transactionHistoryStatus == WalletLoadStatus.loading &&
        !bloc.state.isLoadingMoreTransactions) {
      await bloc.stream.firstWhere(
        (state) => state.transactionHistoryStatus != WalletLoadStatus.loading,
      );
      return;
    }
    bloc.add(const RefreshTransactionHistoryEvent());
    await bloc.stream.firstWhere(
      (state) =>
          state.transactionHistoryStatus != WalletLoadStatus.loading &&
          !state.isLoadingMoreTransactions,
    );
  }

  void _handleBack(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      context.pop();
      return;
    }
    context.read<LandingCubit>().changeTab(LandingTab.home);
  }
}
