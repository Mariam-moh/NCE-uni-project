import 'package:flutter/material.dart';
import '../../../../core/widgets/widgets.dart';
import '../widgets/error_card.dart';

/// Displays a full-screen error card when login credentials are invalid.
///
/// Receives an optional [message] argument via route arguments.
/// Tapping "Try Again" pops back to the [LoginScreen].
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  static const String _defaultMessage =
      'Login credentials are not registered in\nour database';

  @override
  Widget build(BuildContext context) {
    // Allow a custom message to be passed via route arguments
    final String? routeMessage =
        ModalRoute.of(context)?.settings.arguments as String?;
    final String message = routeMessage ?? _defaultMessage;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: ErrorCard(
              message: message,
              buttonLabel: 'Try Again',
              onButtonPressed: () {
                // Pop back to login (keeps login in the stack)
                Navigator.of(context).pop();
              },
            ),
          ),
        ),
      ),
    );
  }
}
