import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'blocs/auth/auth_bloc.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/theme.dart';
import 'di/injection.dart';

/// Global navigator key so the root-level AuthBloc listener can navigate
/// without a BuildContext (e.g. when AuthSessionExpired fires deep in the tree).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  configureDependencies();

  GoogleFonts.config.allowRuntimeFetching = true;

  // Portrait-up only.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const NceApp());
}

class NceApp extends StatelessWidget {
  const NceApp({super.key});

  @override
  Widget build(BuildContext context) {
    // AuthBloc is provided at the root so there is exactly ONE instance for the
    // entire app lifetime (Fix: Issue 2 — factory produced multiple instances).
    // Every dashboard screen reads this bloc via context.read<AuthBloc>() or
    // BlocProvider.of<AuthBloc>(context) instead of creating a new one via getIt.
    return BlocProvider<AuthBloc>(
      create: (_) => getIt<AuthBloc>(),
      child: Builder(
        builder: (context) {
          return BlocListener<AuthBloc, AuthState>(
            // Fix: Issue 1 — AuthSessionExpired was emitted but never handled.
            // This root listener catches it from any screen and forces login.
            listener: (context, state) {
              if (state is AuthSessionExpired || state is AuthUnauthenticated) {
                navigatorKey.currentState?.pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (_) => false,
                );
              }
            },
            child: MaterialApp(
              title: 'NCE',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              navigatorKey: navigatorKey,
              initialRoute: AppRoutes.splash,
              routes: AppRoutes.routes,
            ),
          );
        },
      ),
    );
  }
}