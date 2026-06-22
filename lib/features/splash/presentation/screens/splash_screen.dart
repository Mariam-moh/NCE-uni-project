// lib/features/splash/presentation/screens/splash_screen.dart
//
// On launch:
//   1. Plays scale + fade + slide animations.
//   2. Simultaneously checks for a stored access token via GET /auth/me.
//   3. If the token is valid  → navigates to the role-appropriate dashboard.
//   4. If no token / expired  → navigates to LoginScreen.
//
// This avoids forcing users to re-login after an app restart.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../blocs/auth/auth_bloc.dart';
import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../../models/models.dart';
import '../widgets/splash_logo.dart';
import '../widgets/splash_title_section.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _titleController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset>  _titleSlide;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _runSplash();
  }

  void _setupAnimations() {
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = Tween<double>(begin: 0.70, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );

    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeIn),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _titleController, curve: Curves.easeOut));
  }

  Future<void> _runSplash() async {
    // Kick off token restore and animations in parallel.
    final results = await Future.wait([
      _playAnimations(),
      _tryRestoreSession(),
    ]);

    if (!mounted) return;

    // results[1] is the route string returned by _tryRestoreSession.
    final route = results[1] as String;
    Navigator.of(context).pushReplacementNamed(route);
  }

  Future<void> _playAnimations() async {
    await _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    await _titleController.forward();
    // Ensure minimum splash visibility regardless of how fast /auth/me responds.
    await Future.delayed(const Duration(milliseconds: 600));
  }

  /// Calls GET /auth/me using the root AuthBloc singleton.
  /// Returns the route to navigate to once the splash is done.
  Future<String> _tryRestoreSession() async {
    final authBloc = context.read<AuthBloc>();

    // If the bloc already has an authenticated user (e.g. hot restart),
    // skip the network call and route directly.
    if (authBloc.state is AuthAuthenticated) {
      return _routeForRole((authBloc.state as AuthAuthenticated).user.role);
    }

    // Dispatch and wait for the profile fetch to complete.
    authBloc.add(const AuthProfileFetchRequested());

    await for (final state in authBloc.stream) {
      if (state is AuthAuthenticated) {
        return _routeForRole(state.user.role);
      }
      // Any non-loading terminal state → go to login.
      if (state is! AuthLoading) return AppRoutes.login;
    }

    return AppRoutes.login;
  }

  String _routeForRole(UserRole role) => switch (role) {
        UserRole.student    => AppRoutes.dashboard,
        UserRole.supervisor => AppRoutes.dashboard,
        UserRole.monitor    => AppRoutes.monitorDashboard,
        UserRole.dean       => AppRoutes.deanDashboard,
      };

  @override
  void dispose() {
    _logoController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: _SplashContent(
            logoScale:  _logoScale,
            logoFade:   _logoFade,
            titleFade:  _titleFade,
            titleSlide: _titleSlide,
          ),
        ),
      ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  final Animation<double> logoScale;
  final Animation<double> logoFade;
  final Animation<double> titleFade;
  final Animation<Offset>  titleSlide;

  const _SplashContent({
    required this.logoScale,
    required this.logoFade,
    required this.titleFade,
    required this.titleSlide,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(flex: 38),
        Center(
          child: SplashLogo(
            scaleAnimation: logoScale,
            fadeAnimation:  logoFade,
          ),
        ),
        const SizedBox(height: 32),
        SplashTitleSection(
          fadeAnimation:  titleFade,
          slideAnimation: titleSlide,
        ),
        const Spacer(flex: 45),
      ],
    );
  }
}
