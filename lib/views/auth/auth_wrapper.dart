import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_state.dart';
import 'phone_input_view.dart';
import 'otp_screen.dart';
import 'nickname_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.debit,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }

          Widget activeCard = const PhoneInputView();

          if (state is AuthOtpVerificationRequired) {
            activeCard = OtpVerificationView(state: state);
          } else if (state is AuthNicknameRequired) {
            activeCard = NicknameRequiredView(state: state);
          } else if (state is AuthPhoneInputRequired) {
            activeCard = PhoneInputView(
              error: state.error,
              isLoading: state.isLoading,
            );
          }

          return SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: activeCard,
            ),
          );
        },
      ),
    );
  }
}
