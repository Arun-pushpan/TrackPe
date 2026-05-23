import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class OnboardingCompleted extends AuthEvent {}

class PhoneSubmitted extends AuthEvent {
  final String phone;

  const PhoneSubmitted(this.phone);

  @override
  List<Object?> get props => [phone];
}

class OtpSubmitted extends AuthEvent {
  final String otp;

  const OtpSubmitted(this.otp);

  @override
  List<Object?> get props => [otp];
}

class NicknameSubmitted extends AuthEvent {
  final String nickname;

  const NicknameSubmitted(this.nickname);

  @override
  List<Object?> get props => [nickname];
}

class LogoutRequested extends AuthEvent {}

class UpdateNickname extends AuthEvent {
  final String nickname;

  const UpdateNickname(this.nickname);

  @override
  List<Object?> get props => [nickname];
}

