import '../data/api_client.dart';
import '../data/local_storage.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final LocalStorage _localStorage = LocalStorage();

  // Initialization
  Future<void> init() async {
    await _localStorage.init();
  }

  // Onboarding controls
  bool get isOnboardingCompleted => _localStorage.isOnboardingCompleted;
  Future<void> setOnboardingCompleted(bool completed) async {
    await _localStorage.setOnboardingCompleted(completed);
  }

  // Auth getters
  bool get isAuthenticated => _localStorage.isAuthenticated;
  String? get nickname => _localStorage.nickname;
  String? get token => _localStorage.token;
  String? get phone => _localStorage.phone;

  /// Step 1: Send OTP
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    // Standardize phone string
    await _localStorage.setPhone(phone);
    return await _apiClient.sendOtp(phone);
  }

  /// Step 2: Verify OTP
  Future<Map<String, dynamic>> verifyOtp(String enteredOtp) async {
    final phone = _localStorage.phone;
    if (phone == null) {
      throw Exception('Phone number not found. Please restart authentication.');
    }

    final response = await _apiClient.verifyOtp(phone, enteredOtp);

    // If user already exists, complete the login locally
    if (response['user_exists'] == true) {
      await _localStorage.setNickname(response['nickname'] as String);
      await _localStorage.setToken(response['token'] as String);
    }

    return response;
  }

  /// Step 3: Create Account for New User
  Future<void> createAccount(String nickname) async {
    final phone = _localStorage.phone;
    if (phone == null) {
      throw Exception('Phone number not found. Please restart authentication.');
    }

    final response = await _apiClient.createAccount(phone, nickname);

    // Save token and nickname locally
    await _localStorage.setNickname(response['nickname'] as String);
    await _localStorage.setToken(response['token'] as String);
  }

  /// Logout and clear credentials
  Future<void> logout() async {
    await _localStorage.clearSession();
  }

  /// Update user nickname locally and on the mock server
  Future<void> updateNickname(String newNickname) async {
    if (newNickname.trim().isEmpty) {
      throw Exception('Nickname cannot be empty.');
    }
    await _localStorage.setNickname(newNickname);
    final currentPhone = _localStorage.phone;
    if (currentPhone != null) {
      _apiClient.updateNicknameOnServer(currentPhone, newNickname);
    }
  }
}

