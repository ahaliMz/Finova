import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/transaction_provider.dart';
import 'src/finova_shared.dart';
import 'pages/splash_page.dart';
import 'pages/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase app already initialized
    if (!e.toString().contains('duplicate-app')) rethrow;
  }
  
  runApp(const FinovaApp());
}

class FinovaApp extends StatelessWidget {
  const FinovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: FinovaColors.emerald);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Finova',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: scheme,
          scaffoldBackgroundColor: FinovaColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: FinovaColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
          ),
        ),
        home: const AuthGate(),
      ),
    );
  }
}

/// Decides which screen to show based on auth state, and keeps the
/// TransactionProvider bound to the current user.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: FinovaColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        // Bind provider to the user after this frame to avoid
        // notifyListeners() during build.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<TransactionProvider>().bind(user?.uid);
        });

        return user == null ? const SplashPage() : const MainShell();
      },
    );
  }
}
