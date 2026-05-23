import 'package:flutter_test/flutter_test.dart';
import 'package:trackpe/core/app/my_app.dart';
import 'package:trackpe/repositories/auth_repository.dart';
import 'package:trackpe/repositories/category_repository.dart';
import 'package:trackpe/repositories/transaction_repository.dart';
import 'package:trackpe/views/splash/splash.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    final authRepository = AuthRepository();
    final categoryRepository = CategoryRepository();
    final transactionRepository = TransactionRepository();

    await tester.pumpWidget(
      MyApp(
        authRepository: authRepository,
        categoryRepository: categoryRepository,
        transactionRepository: transactionRepository,
      ),
    );

    // Verify the root widget is present
    expect(find.byType(MyApp), findsOneWidget);

    // Verify that the splash screen opens first
    expect(find.byType(SplashView), findsOneWidget);
  });
}
