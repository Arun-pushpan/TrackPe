import 'dart:math';
import 'package:flutter/foundation.dart' hide Category;
import '../../models/category.dart';
import '../../models/transaction.dart';

class ApiClient {
  // Singleton instance
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  // Simulated network latency
  static const Duration _simulatedLatency = Duration(milliseconds: 1000);

  // Simulated server-side storage
  final Map<String, String> _registeredPhones = {
    '+919999999999': 'Naazley',
    '+918606000023': 'Naazley', // Matching Figma number!
  };

  final Map<String, String> _tokens = {
    '+919999999999': 'token_naazley_123',
    '+918606000023': 'token_naazley_figma',
  };

  // Temp storage for active login OTPs
  final Map<String, String> _pendingOtps = {};

  /// Phase 1 - Auth Step 1: Phone submission
  /// Generates a random 6-digit OTP code and returns whether the phone exists in the cloud.
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    await Future.delayed(_simulatedLatency);

    // Sanitize phone number (remove spaces, etc.)
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');

    // Check if user exists
    final bool exists = _registeredPhones.containsKey(cleanPhone);

    // Generate random 6-digit OTP code
    final random = Random();
    final String otp = (100000 + random.nextInt(900000)).toString();

    // Cache the OTP code locally on this mock server
    _pendingOtps[cleanPhone] = otp;

    if (kDebugMode) {
      print('--- MOCK CLOUD SERVER ---');
      print('Phone: $cleanPhone');
      print('User Exists: $exists');
      print('Generated OTP: $otp');
      print('-------------------------');
    }

    return {'user_exists': exists, 'otp': otp};
  }

  /// Phase 1 - Auth Step 2: OTP Verification
  /// Returns nickname and token if exists, else returns incomplete state for account creation.
  Future<Map<String, dynamic>> verifyOtp(
    String phone,
    String enteredOtp,
  ) async {
    await Future.delayed(_simulatedLatency);
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');

    if (!_pendingOtps.containsKey(cleanPhone)) {
      throw Exception('Session expired. Please request OTP again.');
    }

    final String correctOtp = _pendingOtps[cleanPhone]!;
    if (enteredOtp != correctOtp) {
      throw Exception('Invalid OTP code. Please try again.');
    }

    // OTP Verified successfully! Clear the session
    _pendingOtps.remove(cleanPhone);

    final bool exists = _registeredPhones.containsKey(cleanPhone);
    if (exists) {
      final nickname = _registeredPhones[cleanPhone]!;
      final token = _tokens[cleanPhone]!;
      return {
        'success': true,
        'user_exists': true,
        'nickname': nickname,
        'token': token,
      };
    } else {
      return {
        'success': true,
        'user_exists': false,
        'message': 'Please supply nickname to create account.',
      };
    }
  }

  /// Phase 1 - Auth Step 3 (New User): Registration
  /// Registers new user, returns profile information and authentication token.
  Future<Map<String, dynamic>> createAccount(
    String phone,
    String nickname,
  ) async {
    await Future.delayed(_simulatedLatency);
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');

    if (nickname.trim().isEmpty) {
      throw Exception('Nickname cannot be empty.');
    }

    // Register on our mock server
    _registeredPhones[cleanPhone] = nickname;
    final token =
        'token_${nickname.toLowerCase().replaceAll(' ', '')}_${Random().nextInt(1000)}';
    _tokens[cleanPhone] = token;

    if (kDebugMode) {
      print('--- NEW ACCOUNT CREATED ---');
      print('Phone: $cleanPhone | Nickname: $nickname | Token: $token');
      print('----------------------------');
    }

    return {'success': true, 'nickname': nickname, 'token': token};
  }

  /// Phase 3 - Relational Syncing
  /// Pushes local unsynced categories and returns remote list.
  Future<List<Category>> syncCategories(List<Category> localCategories) async {
    await Future.delayed(_simulatedLatency);
    // Remote returns everything successfully synced
    return localCategories.map((c) => c.copyWith(isSynced: true)).toList();
  }

  /// Phase 3 - Relational Syncing
  /// Pushes local unsynced transactions and returns remote list.
  Future<List<Transaction>> syncTransactions(
    List<Transaction> localTransactions,
  ) async {
    await Future.delayed(_simulatedLatency);
    // Remote returns everything successfully synced
    return localTransactions.map((t) => t.copyWith(isSynced: true)).toList();
  }

  /// Update nickname on the mock server
  void updateNicknameOnServer(String phone, String newNickname) {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    if (_registeredPhones.containsKey(cleanPhone)) {
      _registeredPhones[cleanPhone] = newNickname;
    }
  }
}

