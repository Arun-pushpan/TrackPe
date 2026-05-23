import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/category/category_bloc.dart';
import '../../viewmodels/category/category_event.dart';
import '../../viewmodels/sync/sync_bloc.dart';
import '../../viewmodels/sync/sync_event.dart';
import '../../viewmodels/sync/sync_state.dart';
import '../../viewmodels/transaction/transaction_bloc.dart';
import '../../viewmodels/transaction/transaction_event.dart';
import '../home/home_page.dart';
import '../transactions/transactions_page.dart';
import '../categories/categories_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _syncAnimationController;

  final List<Widget> _pages = [
    const HomePage(),
    const TransactionsPage(),
    const CategoriesPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Animation controller for spinning the sync 🔄 icon
    _syncAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _syncAnimationController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _triggerSync() {
    context.read<SyncBloc>().add(TriggerSync());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SyncBloc, SyncState>(
      listener: (context, state) {
        if (state is SyncInProgress) {
          // Play active sync spin animation
          _syncAnimationController.repeat();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.sync, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Cloud synchronization in progress...'),
                ],
              ),
              duration: Duration(days: 1), // Keeps it open until completed
              backgroundColor: AppTheme.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is SyncSuccess) {
          // Stop sync animation and refresh data stores
          _syncAnimationController.stop();
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Database successfully synced with cloud server!'),
                ],
              ),
              backgroundColor: AppTheme.credit,
              duration: Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );

          // Trigger refresh inside local sqlite repositories
          context.read<TransactionBloc>().add(LoadTransactions());
          context.read<CategoryBloc>().add(LoadCategories());
        } else if (state is SyncFailure) {
          _syncAnimationController.stop();
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Sync failed: ${state.error}'),
              backgroundColor: AppTheme.debit,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        body: _pages[_currentIndex],

        // CUSTOM NAV BAR MATCHING FIGMA DESIGN GRAPHICS
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 64,
            margin: const EdgeInsets.fromLTRB(77, 8, 77, 24),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: AppTheme.border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(index: 0, iconData: Icons.pie_chart, label: ''),
                _buildSyncNavItem(index: 1, iconData: Icons.history, label: ''),
                _buildNavItem(index: 2, iconData: Icons.category, label: ''),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData iconData,
    required String label,
  }) {
    final bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        // Fix 1: Make height and width equal so the border radius creates a perfect circle
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(27), // Half of width/height
        ),
        // Fix 2: Center the icon perfectly inside the container
        child: Center(
          child: Icon(
            iconData,
            color: isSelected ? Colors.white : AppTheme.textSecondary,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildSyncNavItem({
    required int index,
    required IconData iconData,
    required String label,
  }) {
    final bool isSelected = _currentIndex == index;

    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, syncState) {
        final bool isSyncing = syncState is SyncInProgress;

        return GestureDetector(
          onTap: () => _onTabSelected(index),
          onLongPress: _triggerSync,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(27), // Half of width/height
            ),
            child: Center(
              child: isSyncing
                  ? RotationTransition(
                turns: _syncAnimationController,
                child: const Icon(
                  Icons.sync,
                  color: Colors.white,
                  size: 24,
                ),
              )
                  : Icon(
                iconData,
                color: isSelected
                    ? Colors.white
                    : AppTheme.textSecondary,
                size: 24,
              ),
            ),
          ),
        );
      },
    );
  }
}
