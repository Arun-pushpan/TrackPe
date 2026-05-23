import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthOnboardingRequired extends AuthState {}

class AuthPhoneInputRequired extends AuthState {
  final String? error;
  final bool isLoading;

  const AuthPhoneInputRequired({this.error, this.isLoading = false});

  @override
  List<Object?> get props => [error, isLoading];
}

class AuthOtpVerificationRequired extends AuthState {
  final String phone;
  final String testOtp; // OTP code returned by mock API to display on-screen
  final bool isLoading;
  final String? error;

  const AuthOtpVerificationRequired({
    required this.phone,
    required this.testOtp,
    this.isLoading = false,
    this.error,
  });

  AuthOtpVerificationRequired copyWith({
    String? phone,
    String? testOtp,
    bool? isLoading,
    String? error,
  }) {
    return AuthOtpVerificationRequired(
      phone: phone ?? this.phone,
      testOtp: testOtp ?? this.testOtp,
      isLoading: isLoading ?? this.isLoading,
      error: error, // Can clear error by letting it be null
    );
  }

  @override
  List<Object?> get props => [phone, testOtp, isLoading, error];
}

class AuthNicknameRequired extends AuthState {
  final String phone;
  final bool isLoading;
  final String? error;

  const AuthNicknameRequired({
    required this.phone,
    this.isLoading = false,
    this.error,
  });

  AuthNicknameRequired copyWith({
    String? phone,
    bool? isLoading,
    String? error,
  }) {
    return AuthNicknameRequired(
      phone: phone ?? this.phone,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [phone, isLoading, error];
}

class Authenticated extends AuthState {
  final String nickname;
  final String token;

  const Authenticated({required this.nickname, required this.token});

  @override
  List<Object?> get props => [nickname, token];
}

class Unauthenticated extends AuthState {}

class AuthFailure extends AuthState {
  final String message;

  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}
