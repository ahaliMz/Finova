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
  const FinovaApp({
    super.key,
    this.authStateStream,
    this.transactionProvider,
  });

  final Stream<User?>? authStateStream;
  final TransactionProvider? transactionProvider;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: FinovaColors.emerald);

    return MultiProvider(
      providers: [
        if (transactionProvider != null)
          ChangeNotifierProvider<TransactionProvider>.value(
            value: transactionProvider!,
          )
        else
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
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            foregroundColor: FinovaColors.navy,
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          dividerTheme: const DividerThemeData(
            color: FinovaColors.border,
            thickness: 0.8,
          ),
        ),
        home: AuthGate(authStateStream: authStateStream),
      ),
    );
  }
}

/// Decides which screen to show based on auth state, and keeps the
/// TransactionProvider bound to the current user.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.authStateStream});

  final Stream<User?>? authStateStream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStateStream ?? FirebaseAuth.instance.authStateChanges(),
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
          if (context.mounted) {
            context.read<TransactionProvider>().bind(user?.uid);
          }
        });

        return user == null ? const SplashPage() : const MainShell();
      },
    );
  }
}
