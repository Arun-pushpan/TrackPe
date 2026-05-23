import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:trackpe/core/utils/extension.dart';
import '../../core/theme/app_theme.dart';
import '../../models/transaction.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_state.dart';
import '../../viewmodels/category/category_bloc.dart';
import '../../viewmodels/category/category_state.dart';
import '../../viewmodels/transaction/transaction_bloc.dart';
import '../../viewmodels/transaction/transaction_event.dart';
import '../../viewmodels/transaction/transaction_state.dart';
import '../widgets/add_transaction_bottomsheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    // Load local relational transactions
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  void _showAddTransactionSheet() {
    final categoryState = context.read<CategoryBloc>().state;
    if (categoryState is CategoryLoaded &&
        categoryState.categories.isNotEmpty) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const AddTransactionBottomSheet(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please create at least one category first in the Category Management tab.',
          ),
          backgroundColor: AppTheme.debit,
        ),
      );
    }
  }

  IconData _getCategoryIcon(String? categoryName) {
    if (categoryName == null) return Icons.monetization_on_outlined;
    switch (categoryName.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'bills':
      case 'utilities':
        return Icons.receipt_long;
      case 'transport':
      case 'travel':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
      case 'leisure':
        return Icons.movie;
      default:
        return Icons.monetization_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, state) {
              if (state is TransactionLoading) {
                return _buildShimmerLoading();
              } else if (state is TransactionLoaded) {
                return _buildHomeContent(state);
              } else if (state is TransactionFailure) {
                return Center(
                  child: Text(
                    'Error loading home: ${state.error}',
                    style: const TextStyle(color: AppTheme.debit),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      floatingActionButton: Container(
        height: 64,
        width: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.credit2, AppTheme.credit3],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF34FF4C).withOpacity(.15),
              blurRadius: 25,
              spreadRadius: 0,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: _showAddTransactionSheet,
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 30, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildHomeContent(TransactionLoaded state) {
    // Get active user nickname
    final authState = context.read<AuthBloc>().state;
    String nickname = 'User';
    if (authState is Authenticated) {
      nickname = authState.nickname;
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TransactionBloc>().add(LoadTransactions());
      },
      color: AppTheme.primary,
      backgroundColor: AppTheme.surface,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Header / Welcome section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24.0, bottom: 24.0),
              child: Text(
                '👋 Welcome, $nickname!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),

          // Total Income / Expense Cards
          SliverToBoxAdapter(
            child: Row(
              children: [
                // Total Income (Green Gradient)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.credit, AppTheme.credit4],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.credit.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Income',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        8.height,
                        Row(
                          children: [
                            const Icon(
                              Icons.arrow_downward,
                              color: AppTheme.textPrimary,
                              size: 20,
                            ),
                            2.width,
                            Expanded(
                              child: Text(
                                _currencyFormat.format(state.totalIncome),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                12.width,

                // Total Expense (Red Gradient)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.debit, AppTheme.debit2],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.debit.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Expense',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        8.height,
                        Row(
                          children: [
                            const Icon(
                              Icons.arrow_upward_outlined,
                              color: AppTheme.textPrimary,
                              size: 20,
                            ),
                            4.width,
                            Expanded(
                              child: Text(
                                _currencyFormat.format(state.totalExpense),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Monthly Limit alert card matching Figma design
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Card(
                color: AppTheme.background2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MONTHLY LIMIT',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                      10.height,

                      // Fraction text: current month sum / limit
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            _currencyFormat.format(state.monthlyExpense),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: state.isLimitExceeded
                                  ? AppTheme.debit
                                  : AppTheme.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            ' / ${_currencyFormat.format(state.budgetLimit)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      12.height,

                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: state.budgetUsedPercentage,
                          minHeight: 6,
                          backgroundColor: AppTheme.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            state.isLimitExceeded
                                ? AppTheme.debit
                                : AppTheme.credit,
                          ),
                        ),
                      ),
                      10.height,

                      // Percent Remaining string
                      Text(
                        state.isLimitExceeded
                            ? 'Limit Exceeded'
                            : state.remainingPercentageString,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: state.isLimitExceeded
                              ? AppTheme.debit
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 8, bottom: 24),
              child: Divider(
                color: AppTheme.background2,
                thickness: 2,
                height: 1,
              ),
            ),
          ),
          // Recent Transactions Header
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 12.0),
              child: Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),

          // List of Recent 10 Transactions
          if (state.recentTransactions.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Text(
                    'No recent transactions found.\nClick the "+" to add your first transaction.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textMuted, height: 1.5),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final tx = state.recentTransactions[index];
                return _buildTransactionCard(tx);
              }, childCount: state.recentTransactions.length),
            ),

          // Add spacing for bottom nav bar buffer
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Transaction tx) {
    final amountSign = tx.isDebit ? '-' : '+';
    final amountColor = tx.isDebit ? AppTheme.debit3 : AppTheme.credit2;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.bottomSheet),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Icon container
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.bottomSheet,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: Icon(
                _getCategoryIcon(tx.categoryName),
                color: AppTheme.textPrimary,
                size: 20,
              ),
            ),
            14.width,

            // Note & Date & Joined Category Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.note,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  2.height,
                  Text(
                    tx.categoryName ?? 'Uncategorized',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // Amount and Soft Delete action
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [

                Text(
                  _dateFormat.format(tx.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                4.height,
                Text(
                  '$amountSign${_currencyFormat.format(tx.amount)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: amountColor,
                  ),
                ),
              ],
            ),
            8.width,
            GestureDetector(
              onTap: () => _confirmDelete(tx.id),
              child: const Icon(
                Icons.delete,
                color: AppTheme.debit3,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String txId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text(
          'Are you sure you want to delete this transaction locally? It will soft-delete and sync to the cloud.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionBloc>().add(DeleteTransaction(txId));
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppTheme.debit,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PREMIUM LOADING SKELETON DISPLAY USING SHIMMER EFFECT
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E1E24),
      highlightColor: const Color(0xFF2D2D36),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.height,
            // Header shimmer
            Container(height: 24, width: 140, color: Colors.white),
            6.height,
            Container(height: 14, width: 220, color: Colors.white),
            24.height,

            // Metrics card shimmer
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                12.width,
                Expanded(
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
            20.height,

            // Limit card shimmer
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            24.height,

            // List header shimmer
            Container(height: 20, width: 150, color: Colors.white),
            16.height,

            // Cards shimmer
            Column(
              children: List.generate(
                4,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Container(
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
