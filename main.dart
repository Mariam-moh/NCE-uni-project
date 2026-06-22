// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lib/blocs/auth/auth_bloc.dart';
import 'lib/core/constants/user_role.dart';
import 'lib/di/injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const NceApp());
}

class NceApp extends StatelessWidget {
  const NceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // AuthBloc is app-wide; fetch profile on launch
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(const AuthProfileFetchRequested()),
        ),
      ],
      child: MaterialApp(
        title: 'NCE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A237E)),
          useMaterial3: true,
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return switch (state) {
              AuthAuthenticated() => const _HomeRouter(),
              AuthUnauthenticated() => const _LoginPlaceholder(),
              AuthLoading() => const _SplashScreen(),
              _ => const _LoginPlaceholder(),
            };
          },
        ),
      ),
    );
  }
}

// ─── Placeholder screens (replace with your real screens) ────────────────────

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _LoginPlaceholder extends StatelessWidget {
  const _LoginPlaceholder();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('NCE – Login')),
    body: Center(
      child: ElevatedButton(
        onPressed: () {
          // Example: trigger login
          context.read<AuthBloc>().add(
            const AuthLoginRequested(
              nationalId: 'STUDENT_001',
              password: 'password123',
              role: UserRole.student,
            ),
          );
        },
        child: const Text('Demo Login'),
      ),
    ),
  );
}

class _HomeRouter extends StatelessWidget {
  const _HomeRouter();

  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthBloc>().state as AuthAuthenticated).user;
    return Scaffold(
      appBar: AppBar(title: Text('Welcome ${user.name ?? user.nationalId}')),
      body: Center(child: Text('Role: ${user.role.name}\nReplace with role-based routing')),
    );
  }
}
