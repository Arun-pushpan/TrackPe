import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constant/style.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_event.dart';
import '../../viewmodels/auth/auth_state.dart';
import '../../core/utils/extension.dart';

class NicknameRequiredView extends StatefulWidget {
  final AuthNicknameRequired state;

  const NicknameRequiredView({super.key, required this.state});

  @override
  State<NicknameRequiredView> createState() => _NicknameRequiredViewState();
}

class _NicknameRequiredViewState extends State<NicknameRequiredView> {
  final TextEditingController _nicknameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _hasTextNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _nicknameController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _nicknameController.removeListener(_onTextChanged);
    _nicknameController.dispose();
    _hasTextNotifier.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    _hasTextNotifier.value = _nicknameController.text.trim().isNotEmpty;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        NicknameSubmitted(_nicknameController.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            108.height,
            const Text(
              '👋 What should we call you?',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: AppTheme.textPrimary,
              ),
            ),
            8.height,
            const Text(
              'This name stays only on your device.',
              style: TextStyle(fontSize: 15, color: AppTheme.textSecondary),
            ),
            40.height,

            // Name field with dynamic validation green checkmark
            ValueListenableBuilder<bool>(
              valueListenable: _hasTextNotifier,
              builder: (context, hasText, child) {
                return TextFormField(
                  controller: _nicknameController,
                  autofocus: true,
                  style: bold16,
                  decoration: InputDecoration(
                    hintText: 'Eg: Johnnie',
                    fillColor: AppTheme.background2,
                    suffixIcon: hasText
                        ? const Padding(
                      padding: EdgeInsets.only(right: 12.0),
                      child: Icon(Icons.check_circle_outline_rounded, color: AppTheme.credit2),
                    )
                        : null,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a nickname';
                    }
                    return null;
                  },
                );
              },
            ),

            if (widget.state.error != null) ...[
              12.height,
              Text(
                widget.state.error!,
                style: const TextStyle(color: AppTheme.debit, fontSize: 13),
              ),
            ],

            24.height,

            ValueListenableBuilder<bool>(
              valueListenable: _hasTextNotifier,
              builder: (context, hasText, child) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hasText ? AppTheme.primary : AppTheme.primary,
                    disabledBackgroundColor: AppTheme.primary.withValues(alpha: 0.4),
                    foregroundColor: hasText ? Colors.white : Colors.white54,
                  ),
                  onPressed: (!hasText || widget.state.isLoading) ? null : _submit,
                  child: widget.state.isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Continue'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}