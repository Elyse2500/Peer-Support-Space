import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'repositories/firebase_repository.dart';
import 'services/auth_service.dart';
import 'providers/app_state_provider.dart';
import 'screens/onboarding_disclaimer_screen.dart';
import 'screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase fallback initialization handling
  }

  final repository = FirebaseRepository();
  repository.initStreams();
  final authService = AuthService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppStateProvider>(
          create: (_) => AppStateProvider(
            repository: repository,
            authService: authService,
          ),
        ),
      ],
      child: PeerSupportApp(repository: repository),
    ),
  );
}

class PeerSupportApp extends StatelessWidget {
  final FirebaseRepository repository;

  const PeerSupportApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peer Support Space',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00897B), // Teal accent
          primary: const Color(0xFF00897B),
          secondary: const Color(0xFF00acc1),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
