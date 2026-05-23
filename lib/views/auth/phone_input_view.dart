import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constant/style.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_event.dart';
import '../../core/utils/extension.dart';

class PhoneInputView extends StatefulWidget {
  final String? error;
  final bool isLoading;

  const PhoneInputView({super.key, this.error, this.isLoading = false});

  @override
  State<PhoneInputView> createState() => _PhoneInputViewState();
}

class _PhoneInputViewState extends State<PhoneInputView> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _isValidPhoneNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneChanged);
  }

  void _onPhoneChanged() {
    final phone = _phoneController.text.replaceAll(' ', '');
    _isValidPhoneNotifier.value =
        RegExp(r'^[0-9]+$').hasMatch(phone) && phone.length == 10;
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    _isValidPhoneNotifier.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final String phone = '+91${_phoneController.text.trim()}';
      context.read<AuthBloc>().add(PhoneSubmitted(phone));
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
              'Get Started',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: AppTheme.textPrimary,
              ),
            ),
            8.height,
            const Text(
              'Log In Using Phone & OTP',
              style: TextStyle(fontSize: 15, color: AppTheme.textSecondary),
            ),
            40.height,

            // Phone Field container matching design
            Container(
              decoration: BoxDecoration(
                color: AppTheme.background2,
                borderRadius: BorderRadius.circular(12),
                // border: Border.all(color: AppTheme.border, width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('+91', style: bold16),
                  12.width,
                  Container(height: 24, width: 1, color: AppTheme.border),
                  12.width,
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: bold16,
                      decoration: const InputDecoration(
                        hintText: 'Phone Number',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter phone number';
                        }
                        //remove space
                        final phone = value.replaceAll(' ', '');
                        // Check only digits
                        if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
                          return 'Only numbers allowed';
                        }

                        // Check exact 10 digits
                        if (phone.length != 10) {
                          return 'Enter valid 10-digit number';
                        }

                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),

            if (widget.error != null) ...[
              12.height,
              Text(
                widget.error!,
                style: const TextStyle(color: AppTheme.debit, fontSize: 13),
              ),
            ],

            24.height,

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
              ),
              onPressed:  _submit,
              child: widget.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
