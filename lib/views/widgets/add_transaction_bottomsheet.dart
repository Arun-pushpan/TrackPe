import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trackpe/core/utils/extension.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/category/category_bloc.dart';
import '../../viewmodels/category/category_state.dart';
import '../../viewmodels/transaction/transaction_bloc.dart';
import '../../viewmodels/transaction/transaction_event.dart';

class AddTransactionBottomSheet extends StatefulWidget {
  const AddTransactionBottomSheet({super.key});

  @override
  State<AddTransactionBottomSheet> createState() =>
      _AddTransactionBottomSheetState();
}

class _AddTransactionBottomSheetState extends State<AddTransactionBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  String _txType = 'debit'; // Default to debit/expense as per design
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();

    // Auto-select the first available category if populated
    final categoryState = context.read<CategoryBloc>().state;
    if (categoryState is CategoryLoaded &&
        categoryState.categories.isNotEmpty) {
      _selectedCategoryId = categoryState.categories.first.id;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategoryId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a category first.'),
            backgroundColor: AppTheme.debit,
          ),
        );
        return;
      }

      final double amount = double.parse(_amountController.text.trim());
      final String note = _noteController.text.trim();

      context.read<TransactionBloc>().add(
        AddTransaction(
          amount: amount,
          note: note,
          type: _txType,
          categoryId: _selectedCategoryId!,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bottomSheet,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border(top: BorderSide(color: AppTheme.border, width: 1.5)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom +
            24, // Adapts layout dynamically above keyboards
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header indicator and close trigger
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add Transaction',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              24.height,

              // Segmented Tabs
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  // color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.bottomSheetBoarder,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Expense Tab
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _txType = 'debit';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _txType == 'debit'
                                ? AppTheme.credit5
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Expense',
                            style: TextStyle(
                              color: _txType == 'debit'
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Income Tab
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _txType = 'credit';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _txType == 'credit'
                                ? AppTheme.credit5
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Income',
                            style: TextStyle(
                              color: _txType == 'credit'
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              20.height,

              // Title/Note Input field
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  fillColor: AppTheme.bottomSheetBoarder.withValues(alpha: 0.2),
                  labelText: 'Title',
                  hintText: 'Grocery Store, electricity, bills...',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title/note';
                  }
                  return null;
                },
              ),
              16.height,

              // Amount Input Field
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
                decoration: InputDecoration(
                  fillColor: AppTheme.bottomSheetBoarder.withValues(alpha: 0.2),
                  label: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Amount ',
                          style: TextStyle(
                            color: Colors.white.withOpacity(.7),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const TextSpan(
                          text: '( ₹ )',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  hintText: 'Enter expense amount',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  final double? numVal = double.tryParse(value);
                  if (numVal == null || numVal <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              20.height,

              // Category Label
              const Text(
                'CATEGORY',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                  letterSpacing: 1,
                ),
              ),
              6.height,

              // Horizontal Category Chip list
              SizedBox(
                height: 48,
                child: BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    if (state is CategoryLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      );
                    } else if (state is CategoryLoaded) {
                      if (state.categories.isEmpty) {
                        return const Center(
                          child: Text(
                            'No categories available. Please add one.',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        );
                      }

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.categories.length,
                        itemBuilder: (context, index) {
                          final category = state.categories[index];
                          final isSelected = _selectedCategoryId == category.id;

                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(category.name),
                              selected: isSelected,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                              selectedColor: AppTheme.primaryDark.withValues(
                                alpha: 0.6,
                              ),
                              backgroundColor: AppTheme.bottomSheet,
                              checkmarkColor: Colors.transparent,
                              disabledColor: AppTheme.bottomSheet,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppTheme.primary2
                                      : AppTheme.bottomSheetBoarder,
                                  width: 1,
                                ),
                              ),
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedCategoryId = category.id;
                                  });
                                }
                              },
                            ),
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              24.height,

              // Warning alert card matching Figma design layout
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.credit6.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.credit6.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.textPrimary,
                      size: 16,
                    ),
                    10.width,
                    Expanded(
                      child: Text(
                        'Everything you add here is saved only on your device.',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              24.height,

              // Primary Save Button
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
