import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_event.dart';
import '../../viewmodels/auth/auth_state.dart';
import '../../core/utils/extension.dart';

class OtpVerificationView extends StatefulWidget {
  final AuthOtpVerificationRequired state;

  const OtpVerificationView({super.key, required this.state});

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  final List<TextEditingController> _controllers = List.generate(
    6,
        (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final ValueNotifier<int> _timerSecondsNotifier = ValueNotifier<int>(32);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timerSecondsNotifier.dispose();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timerSecondsNotifier.value = 32;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSecondsNotifier.value > 0) {
        _timerSecondsNotifier.value--;
      } else {
        _timer?.cancel();
      }
    });
  }

  void _verify() {
    final String otp = _controllers.map((c) => c.text).join();
    if (otp.length == 6) {
      context.read<AuthBloc>().add(OtpSubmitted(otp));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the full 6-digit OTP code'),
          backgroundColor: AppTheme.debit,
        ),
      );
    }
  }

  void _resend() {
    if (_timerSecondsNotifier.value == 0) {
      context.read<AuthBloc>().add(PhoneSubmitted(widget.state.phone));
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String fullPhone = widget.state.phone;
    String displayPhone = fullPhone;
    if (fullPhone.length >= 10) {
      final prefix = fullPhone.substring(0, fullPhone.length - 6);
      final suffix = fullPhone.substring(fullPhone.length - 2);
      displayPhone = '$prefix****$suffix';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          /// Circular back arrow
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: AppTheme.border, width: 1.5),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: AppTheme.textPrimary,
                  size: 20,
                ),
                onPressed: () {
                  context.read<AuthBloc>().add(LogoutRequested());
                },
              ),
            ),
          ),
          24.height,

          const Text(
            'Verify OTP',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: AppTheme.textPrimary,
            ),
          ),
          8.height,

          Text(
            'Enter the 6-Digit code sent to $displayPhone',
            style: const TextStyle(fontSize: 15, color: AppTheme.textSecondary),
          ),

          8.height,

          GestureDetector(
            onTap: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: const Text(
              'Change Number',
              style: TextStyle(
                color: AppTheme.primaryLight,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          32.height,

          // Testing banner displaying on-screen OTP code
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.background2,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppTheme.primaryLight,
                  size: 20,
                ),
                8.width,
                Expanded(
                  child: Text(
                    'Testing Active OTP Code: ${widget.state.testOtp}',
                    style: const TextStyle(
                      color: AppTheme.primaryLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          24.height,

          // 6 digit cell layout
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              return SizedBox(
                width: 44,
                height: 52,
                child: TextFormField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  maxLength: 1,
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    fillColor: AppTheme.background2,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      // borderSide: const BorderSide(
                      //   color: AppTheme.border,
                      //   width: 1.5,
                      // ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppTheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      if (index < 5) {
                        _focusNodes[index + 1].requestFocus();
                      } else {
                        _focusNodes[index].unfocus();
                        _verify();
                      }
                    } else {
                      if (index > 0) {
                        _focusNodes[index - 1].requestFocus();
                      }
                    }
                  },
                ),
              );
            }),
          ),

          if (widget.state.error != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.state.error!,
              style: const TextStyle(color: AppTheme.debit, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],

          32.height,

          ElevatedButton(
            onPressed: widget.state.isLoading ? null : _verify,
            child: widget.state.isLoading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Text('Verify'),
          ),

          24.height,

          Center(
            child: ValueListenableBuilder<int>(
              valueListenable: _timerSecondsNotifier,
              builder: (context, timerSeconds, child) {
                return GestureDetector(
                  onTap: _resend,
                  child: Text(
                    timerSeconds > 0
                        ? 'Resend OTP in ${timerSeconds}s'
                        : 'Resend OTP',
                    style: TextStyle(
                      color: timerSeconds > 0
                          ? AppTheme.textMuted
                          : AppTheme.primaryLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}