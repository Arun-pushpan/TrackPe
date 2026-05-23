import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<OnboardingCompleted>(_onOnboardingCompleted);
    on<PhoneSubmitted>(_onPhoneSubmitted);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<NicknameSubmitted>(_onNicknameSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<UpdateNickname>(_onUpdateNickname);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.init();

      // Delay for premium splash logo animation completion on reopen
      await Future.delayed(const Duration(milliseconds: 1500));

      if (!_authRepository.isOnboardingCompleted) {
        emit(AuthOnboardingRequired());
      } else if (_authRepository.isAuthenticated) {
        emit(
          Authenticated(
            nickname: _authRepository.nickname!,
            token: _authRepository.token!,
          ),
        );
      } else {
        emit(const AuthPhoneInputRequired());
      }
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onOnboardingCompleted(
    OnboardingCompleted event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.setOnboardingCompleted(true);
    emit(const AuthPhoneInputRequired());
  }

  Future<void> _onPhoneSubmitted(
    PhoneSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthPhoneInputRequired(isLoading: true));
    try {
      final response = await _authRepository.sendOtp(event.phone);
      emit(
        AuthOtpVerificationRequired(
          phone: event.phone,
          testOtp: response['otp'] as String,
          isLoading: false,
        ),
      );
    } catch (e) {
      emit(AuthPhoneInputRequired(error: e.toString(), isLoading: false));
    }
  }

  Future<void> _onOtpSubmitted(
    OtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AuthOtpVerificationRequired) return;

    emit(currentState.copyWith(isLoading: true, error: null));
    try {
      final response = await _authRepository.verifyOtp(event.otp);

      if (response['user_exists'] == true) {
        emit(
          Authenticated(
            nickname: response['nickname'] as String,
            token: response['token'] as String,
          ),
        );
      } else {
        emit(AuthNicknameRequired(phone: currentState.phone, isLoading: false));
      }
    } catch (e) {
      emit(currentState.copyWith(error: e.toString(), isLoading: false));
    }
  }

  Future<void> _onNicknameSubmitted(
    NicknameSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AuthNicknameRequired) return;

    emit(currentState.copyWith(isLoading: true, error: null));
    try {
      await _authRepository.createAccount(event.nickname);
      emit(
        Authenticated(
          nickname: _authRepository.nickname!,
          token: _authRepository.token!,
        ),
      );
    } catch (e) {
      emit(currentState.copyWith(error: e.toString(), isLoading: false));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.logout();
      emit(const AuthPhoneInputRequired());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onUpdateNickname(
    UpdateNickname event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      try {
        await _authRepository.updateNickname(event.nickname);
        emit(
          Authenticated(
            nickname: event.nickname,
            token: currentState.token,
          ),
        );
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    }
  }
}
