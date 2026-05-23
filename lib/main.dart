import 'package:flutter/material.dart';
import 'core/app/my_app.dart';
import 'core/notifications/notification_manager.dart';
import 'repositories/auth_repository.dart';
import 'repositories/category_repository.dart';
import 'repositories/transaction_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Notification Manager & dynamic permissions
  final notificationManager = NotificationManager();
  await notificationManager.init();
  await notificationManager.requestPermissions();

  // Instantiate Relational Repositories
  final authRepository = AuthRepository();
  final categoryRepository = CategoryRepository();
  final transactionRepository = TransactionRepository();

  runApp(
    MyApp(
      authRepository: authRepository,
      categoryRepository: categoryRepository,
      transactionRepository: transactionRepository,
    ),
  );
}
