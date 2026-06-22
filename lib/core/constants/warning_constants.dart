/// Warning system configuration for the exam proctoring.
class WarningConstants {
  WarningConstants._();

  /// Number of warnings before the exam is automatically terminated.
  static const int maxWarnings = 3;

  /// Duration each warning banner is shown on screen.
  static const Duration bannerDuration = Duration(seconds: 4);

  /// Warning message shown in the banner overlay.
  static String warningMessage(int count) =>
      'Warning $count: Suspicious movement detected!';

  /// Termination message shown on the terminated screen.
  static const String terminationMessage =
      'EXAM TERMINATED: Maximum number of integrity warnings has been exceedeed';
}
