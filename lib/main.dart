import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'viewmodels/auth_view_model.dart';
import 'viewmodels/category_viewmodel.dart';
import 'viewmodels/expense_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/statistics_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/auth/signup_view.dart';
import 'views/expenses/expense_form_page.dart';
import 'views/home/home_view.dart';
import 'views/profile/profile_page.dart';
import 'views/statistics/statistics_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: 'assets/.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl == null || supabaseAnonKey == null) {
    throw Exception(
      'SUPABASE_URL e SUPABASE_ANON_KEY devono essere presenti in assets/.env',
    );
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => ExpenseViewModel()),
        ChangeNotifierProvider(create: (_) => StatisticsViewModel()),
      ],
      child: Consumer<AuthViewModel>(
        builder: (context, auth, _) {
          // ValueKey forza il rebuild del Navigator quando cambia lo stato auth,
          // altrimenti resti su /signup o /login anche dopo login/register.
          return MaterialApp(
            key: ValueKey(auth.isLoggedIn),
            title: 'Aullet',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
              useMaterial3: true,
            ),
            home: auth.isLoggedIn ? const HomeView() : const LoginPage(),
            routes: {
              '/login': (_) => const LoginPage(),
              '/signup': (_) => const SignUpPage(),
              '/home': (_) => const HomeView(),
              '/profile': (_) => const ProfilePage(),
              '/expense/new': (_) => const ExpenseFormPage(),
              '/statistics': (_) => const StatisticsPage(),
            },
          );
        },
      ),
    );
  }
}
