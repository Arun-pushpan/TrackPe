import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/auth_repository.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/transaction_repository.dart';
import '../../routes/app_page.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_event.dart';
import '../../viewmodels/category/category_bloc.dart';
import '../../viewmodels/sync/sync_bloc.dart';
import '../../viewmodels/transaction/transaction_bloc.dart';
import '../theme/app_theme.dart';

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final CategoryRepository categoryRepository;
  final TransactionRepository transactionRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.categoryRepository,
    required this.transactionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<CategoryRepository>.value(value: categoryRepository),
        RepositoryProvider<TransactionRepository>.value(
          value: transactionRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(authRepository: authRepository)..add(AppStarted()),
          ),
          BlocProvider<CategoryBloc>(
            create: (context) =>
                CategoryBloc(categoryRepository: categoryRepository),
          ),
          BlocProvider<TransactionBloc>(
            create: (context) =>
                TransactionBloc(transactionRepository: transactionRepository),
          ),
          BlocProvider<SyncBloc>(
            create: (context) => SyncBloc(
              categoryRepository: categoryRepository,
              transactionRepository: transactionRepository,
            ),
          ),
        ],
        child: Builder(
          builder: (context) {
            final authBloc = BlocProvider.of<AuthBloc>(context);
            final router = AppPages.getRouter(authBloc);
            return MaterialApp.router(
              title: 'TrackPe',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
