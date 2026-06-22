// lib/features/auth/presentation/screens/login_screen.dart
//
// Wired to AuthBloc → AuthRepository → POST /auth/login
// On success: routes based on the role the user selected on the form,
// which must match the role stored on the server for that nationalId.
// AuthBloc is provided at the root in main.dart — no local BlocProvider needed.
 
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
 
import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../models/models.dart';
import '../widgets/login_header.dart';
import '../widgets/role_selector.dart';
 
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
 
  @override
  Widget build(BuildContext context) => const _LoginView();
}
 
class _LoginView extends StatefulWidget {
  const _LoginView();
 
  @override
  State<_LoginView> createState() => _LoginViewState();
}
 
class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.student;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authBloc = context.read<AuthBloc>();
      final state = authBloc.state;
      if (state is AuthSessionExpired) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your session has expired. Please log in again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      if (state is AuthSessionExpired || state is AuthFailureState) {
        authBloc.add(const AuthResetRequested());
      }
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
 
  void _handleLogin() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        nationalId: _idController.text.trim(),
        password: _passwordController.text.trim(),
        role: _selectedRole,
      ),
    );
  }
 
  void _onAuthenticated(UserProfile user) {
    // Socket.IO connection for monitor is opened per-session in the violation
    // log screen (requires sessionId). Nothing to open at login time.
 
    final route = switch (user.role) {
      UserRole.student    => AppRoutes.dashboard,
      UserRole.supervisor => AppRoutes.dashboard,
      UserRole.monitor    => AppRoutes.monitorDashboard,
      UserRole.dean       => AppRoutes.deanDashboard,
    };
    Navigator.of(context).pushReplacementNamed(route);
  }
 
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
        }
        if (state is AuthAuthenticated) {
          _onAuthenticated(state.user);
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: GradientBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              const SizedBox(height: 28),
                              const LoginHeader(),
                              const SizedBox(height: 30),
 
                              // ── National ID ──────────────────────────
                              NceTextField(
                                controller: _idController,
                                hintText: 'National ID',
                                keyboardType: TextInputType.text,
                                leadingIcon: const Icon(
                                  Icons.person_outline_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please enter your National ID';
                                  }
                                  return null;
                                },
                              ),
 
                              const SizedBox(height: 16),
 
                              // ── Password ─────────────────────────────
                              NceTextField(
                                controller: _passwordController,
                                hintText: 'Password',
                                obscureText: _obscurePassword,
                                leadingIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                                suffixWidget: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.subtitleText,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscurePassword = !_obscurePassword),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please enter your password';
                                  }
                                  return null;
                                },
                              ),
 
                              const SizedBox(height: 22),
 
                              // ── Role Selector ────────────────────────
                              RoleSelector(
                                selectedRole: _selectedRole,
                                onRoleChanged: (role) => setState(() => _selectedRole = role),
                              ),
 
                              const SizedBox(height: 28),
 
                              // ── Login Button ─────────────────────────
                              NceButton(
                                label: 'Login',
                                isLoading: state is AuthLoading,
                                onPressed: _handleLogin,
                              ),
 
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
 