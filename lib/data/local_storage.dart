import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  // Keys
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyUserNickname = 'user_nickname';
  static const String _keyUserToken = 'user_token';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyBudgetLimit = 'budget_limit';

  // Singleton instance
  static final LocalStorage _instance = LocalStorage._internal();
  factory LocalStorage() => _instance;
  LocalStorage._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Onboarding
  bool get isOnboardingCompleted =>
      _prefs?.getBool(_keyOnboardingCompleted) ?? false;
  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs?.setBool(_keyOnboardingCompleted, completed);
  }

  // User details
  String? get nickname => _prefs?.getString(_keyUserNickname);
  Future<void> setNickname(String nickname) async {
    await _prefs?.setString(_keyUserNickname, nickname);
  }

  String? get token => _prefs?.getString(_keyUserToken);
  Future<void> setToken(String token) async {
    await _prefs?.setString(_keyUserToken, token);
  }

  String? get phone => _prefs?.getString(_keyUserPhone);
  Future<void> setPhone(String phone) async {
    await _prefs?.setString(_keyUserPhone, phone);
  }

  // Budget Limit Configuration (Default to ₹1000)
  double get budgetLimit => _prefs?.getDouble(_keyBudgetLimit) ?? 1000.0;
  Future<void> setBudgetLimit(double limit) async {
    await _prefs?.setDouble(_keyBudgetLimit, limit);
  }

  // Authentication State
  bool get isAuthenticated => token != null && nickname != null;

  // Clear Session
  Future<void> clearSession() async {
    await _prefs?.remove(_keyUserNickname);
    await _prefs?.remove(_keyUserToken);
    await _prefs?.remove(_keyUserPhone);
  }
}
