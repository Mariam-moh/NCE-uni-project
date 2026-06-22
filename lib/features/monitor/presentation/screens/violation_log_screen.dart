// lib/features/monitor/presentation/screens/violation_log_screen.dart
//
// Wired to:
//   • MonitorBloc          — GET /monitor/exam-report/{examId}/violations (REST fallback)
//   • ViolationSocketService — Socket.IO real-time push ("violation", "session_terminated")
//
// Strategy: Socket.IO is the primary live feed. If the socket cannot connect
// (no sessionId passed, or network error), it falls back to REST polling
// every 5 seconds so the screen always shows data.
//
// Route args: Map { 'examId': int?, 'sessionId': int? }

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/models/violation_entry.dart';
import '../../../../models/models.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/violation_ws_service.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../widgets/monitor_date_bar.dart';
import '../widgets/violation_card.dart';
import '../widgets/violation_screen_header.dart';

class ViolationLogScreen extends StatelessWidget {
  const ViolationLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MonitorBloc>(),
      child: const _ViolationLogView(),
    );
  }
}

class _ViolationLogView extends StatefulWidget {
  const _ViolationLogView();

  @override
  State<_ViolationLogView> createState() => _ViolationLogViewState();
}

class _ViolationLogViewState extends State<_ViolationLogView> {
  List<ViolationEntry> _entries = [];
  List<ActiveSession> _liveSessions = [];
  String? _examTitle;
  Timer? _pollTimer;
  Timer? _wsTimeoutTimer;
  StreamSubscription<LiveViolationEvent>? _violationSub;
  StreamSubscription<WsState>? _wsStateSub;

  final _scrollController = ScrollController();

  int? _examId;
  int? _sessionId;
  bool _bootstrapped = false;

  /// Whether the Socket.IO connection is live. Drives the status chip label.
  bool _wsConnected = false;
  bool _pollingActive = false;

  List<ViolationEntry> get _sorted {
    final list = List<ViolationEntry>.from(_entries);
    list.sort((a, b) => b.warningCount.compareTo(a.warningCount));
    return list;
  }

  /// Live students in this exam (from active-sessions), including 0 warnings.
  List<ViolationEntry> get _liveEntries {
    final byStudent = <int, ActiveSession>{};
    for (final s in _liveSessions) {
      final existing = byStudent[s.studentId];
      if (existing == null || s.warningCount >= existing.warningCount) {
        byStudent[s.studentId] = s;
      }
    }
    return byStudent.values.map((s) {
      return ViolationEntry(
        studentId: s.studentId.toString(),
        studentName: s.studentName ?? 'Student ${s.studentId}',
        warningCount: s.warningCount,
        detectedAt: DateTime.now(),
      );
    }).toList()
      ..sort((a, b) => b.warningCount.compareTo(a.warningCount));
  }

  int get _liveStudentCount => _liveEntries.length;

  List<ViolationEntry> get _displayEntries {
    if (_sorted.isNotEmpty) return _sorted;
    return _liveEntries;
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bootstrapped) return;
    _bootstrapped = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    _examId = args is Map ? args['examId'] as int? : (args is int ? args : null);
    _sessionId = args is Map ? args['sessionId'] as int? : null;

    // REST feed is the reliable path for monitor (all students in the exam).
    _startPollingIfPossible();

    // Optional WS — only when a sessionId is explicitly provided.
    if (_sessionId != null) {
      _connectWebSocket();
    }
  }

  // ── Socket.IO ──────────────────────────────────────────────────────────────

  Future<void> _connectWebSocket() async {
    if (_sessionId == null) return;

    final tokenStorage = getIt<TokenStorage>();
    final service = ViolationSocketService.instance;

    await _wsStateSub?.cancel();
    await _violationSub?.cancel();
    _wsTimeoutTimer?.cancel();

    _wsStateSub = service.stateStream.listen((state) {
      if (!mounted) return;
      setState(() => _wsConnected = state == WsState.connected);
      if (state == WsState.connected) {
        _wsTimeoutTimer?.cancel();
      }
      if (state == WsState.disconnected || state == WsState.error) {
        _wsTimeoutTimer?.cancel();
      }
    });

    _violationSub = service.violationStream.listen((event) {
      if (!mounted) return;
      if (_examId != null) {
        context.read<MonitorBloc>().add(MonitorViolationsFeedFetched(_examId!));
      }
      _scrollToTop();
    });

    // If WS never connects, stop showing "Connecting…" forever.
    _wsTimeoutTimer = Timer(const Duration(seconds: 8), () {
      if (!mounted || _wsConnected) return;
      ViolationSocketService.instance.disconnect();
      setState(() => _wsConnected = false);
    });

    await service.connect(tokenStorage: tokenStorage, sessionId: _sessionId!);
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // ── REST polling fallback ──────────────────────────────────────────────────

  void _startPollingIfPossible() {
    if (_examId == null) return;
    if (_pollTimer != null && _pollTimer!.isActive) return;

    if (mounted) setState(() => _pollingActive = true);

    context.read<MonitorBloc>().add(MonitorViolationsFeedFetched(_examId!));
    context.read<MonitorBloc>().add(const MonitorActiveSessionsFetched());
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      context.read<MonitorBloc>().add(MonitorViolationsFeedFetched(_examId!));
      context.read<MonitorBloc>().add(const MonitorActiveSessionsFetched());
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _wsTimeoutTimer?.cancel();
    _violationSub?.cancel();
    _wsStateSub?.cancel();
    ViolationSocketService.instance.disconnect();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MonitorBloc, MonitorState>(
      listener: (context, state) {
        if (state is MonitorViolationsFeedLoaded) {
          setState(() {
            final merged = <String, ViolationEntry>{
              for (final e in _entries) e.studentId: e,
            };
            for (final v in state.violations) {
              final key  = v.sessionId.toString();
              final name = v.name ?? v.nationalId ?? 'Student #${v.sessionId}';
              final ts   = v.lastViolation?.timestamp ?? DateTime.now();
              final restType = v.lastViolation?.type.value;
              final existingType = merged[key]?.violationType;
              final type = restType ?? existingType;
              merged[key] = ViolationEntry(
                studentId:     key,
                studentName:   name,
                warningCount:  v.warningCount,
                detectedAt:    ts,
                violationType: type,
              );
            }
            _entries = merged.values.toList();
          });
        }
        if (state is MonitorActiveSessionsLoaded && _examId != null) {
          setState(() {
            _liveSessions = state.sessions
                .where((s) =>
                    s.examId == _examId &&
                    (s.status == null || s.status == SessionStatus.active))
                .toList();
            if (_liveSessions.isNotEmpty) {
              _examTitle = _liveSessions.first.examTitle;
            }
          });
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GradientBackground(
          child: SafeArea(
            child: Builder(builder: (context) {
              final display = _displayEntries;
              final hasViolations = _sorted.isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MonitorDateBar(date: DateTime.now()),
                  const SizedBox(height: 4),
                  ViolationScreenHeader(totalViolations: display.length),
                  _ConnectionChip(
                    wsConnected: _wsConnected,
                    pollingActive: _pollingActive,
                    sessionId:   _sessionId,
                    examId:      _examId,
                    examTitle:   _examTitle,
                    liveCount:   _liveStudentCount,
                  ),
                  if (_liveStudentCount > 0 && !hasViolations)
                    _LiveExamBanner(
                      examTitle: _examTitle ?? 'Exam #$_examId',
                      studentCount: _liveStudentCount,
                    ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: display.isEmpty
                        ? _EmptyState(liveStudentCount: _liveStudentCount)
                        : _ViolationFeed(
                            entries:          display,
                            scrollController: _scrollController,
                            showLiveBadge:    !hasViolations,
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                    child: Row(
                      children: [
                        _NavArrow(
                          icon:      Icons.arrow_back_rounded,
                          tooltip:   'Back',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 12),
                        _GetReportButton(
                          onPressed: () => Navigator.of(context).pushNamed(
                            AppRoutes.monitorReport,
                            arguments: _examId != null ? {'examId': _examId} : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Connection status chip ────────────────────────────────────────────────────

class _ConnectionChip extends StatelessWidget {
  final bool wsConnected;
  final bool pollingActive;
  final int? sessionId;
  final int? examId;
  final String? examTitle;
  final int liveCount;

  const _ConnectionChip({
    required this.wsConnected,
    required this.pollingActive,
    required this.sessionId,
    required this.examId,
    this.examTitle,
    this.liveCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;

    if (examId == null) {
      label = 'No exam selected';
      color = AppColors.subtitleText;
    } else if (wsConnected) {
      label = 'Live (Socket.IO)';
      color = const Color(0xFF2E7D32);
    } else if (pollingActive) {
      label = 'Live (API polling)';
      color = AppColors.primaryDark;
    } else if (sessionId != null) {
      label = 'Connecting…';
      color = const Color(0xFFE65100);
    } else {
      label = 'Waiting for exam…';
      color = AppColors.subtitleText;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PulsingDot(color: color, animate: wsConnected || pollingActive),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          if (examTitle != null && examTitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '$examTitle · $liveCount student${liveCount == 1 ? '' : 's'} in exam',
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                color: AppColors.primaryDark.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveExamBanner extends StatelessWidget {
  final String examTitle;
  final int studentCount;

  const _LiveExamBanner({
    required this.examTitle,
    required this.studentCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF43A047).withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            const Icon(Icons.sensors, color: Color(0xFF2E7D32), size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Monitoring live — $studentCount student(s) in exam. '
                'Warnings appear here when the server records a violation.',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11,
                  color: const Color(0xFF1B5E20),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  final bool  animate;
  const _PulsingDot({required this.color, required this.animate});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _anim = Tween<double>(begin: 0.3, end: 1.0).animate(_ctrl);
    if (widget.animate) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_PulsingDot old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.animate && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 1.0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width:  7,
        height: 7,
        decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
      ),
    );
  }
}

// ── Feed ──────────────────────────────────────────────────────────────────────

class _ViolationFeed extends StatelessWidget {
  final List<ViolationEntry> entries;
  final ScrollController scrollController;
  final bool showLiveBadge;

  const _ViolationFeed({
    required this.entries,
    required this.scrollController,
    this.showLiveBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: entries.length,
      itemBuilder: (context, index) => _AnimatedCard(
        key: ValueKey('${entries[index].studentId}_${entries[index].warningCount}'),
        entry: entries[index],
        showInExamBadge: showLiveBadge,
      ),
    );
  }
}

class _AnimatedCard extends StatefulWidget {
  final ViolationEntry entry;
  final bool showInExamBadge;
  const _AnimatedCard({
    super.key,
    required this.entry,
    this.showInExamBadge = false,
  });

  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset>   _slide;
  late Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _slide = Tween<Offset>(begin: const Offset(-0.3, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _fade  = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showInExamBadge)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'IN EXAM NOW',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2E7D32),
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
              ),
            ViolationCard(entry: widget.entry),
          ],
        ),
      ),
    );
  }
}

// ── Misc ──────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final int liveStudentCount;
  const _EmptyState({this.liveStudentCount = 0});

  @override
  Widget build(BuildContext context) {
    final inExam = liveStudentCount > 0;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            inExam ? Icons.people_outline_rounded : Icons.check_circle_outline_rounded,
            size: 60,
            color: inExam
                ? const Color(0xFF2E7D32).withValues(alpha: 0.65)
                : AppColors.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            inExam
                ? '$liveStudentCount student${liveStudentCount == 1 ? '' : 's'} in exam now'
                : 'No students in exam right now',
            style: AppTextStyles.bodyText.copyWith(
              color: inExam ? const Color(0xFF2E7D32) : AppColors.subtitleText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            inExam
                ? 'No violations yet — gestures will appear here when detected'
                : 'Start the exam on a student device, then return here',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.subtitleText.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  final IconData   icon;
  final String     tooltip;
  final VoidCallback onPressed;

  const _NavArrow({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width:  48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
              begin:  Alignment.topLeft,
              end:    Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color:      AppColors.primaryDark.withValues(alpha: 0.28),
                blurRadius: 9,
                offset:     const Offset(0, 3),
              )
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _GetReportButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _GetReportButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width:  140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5F6A), Color(0xFF2E7D8A)],
          begin:  Alignment.centerLeft,
          end:    Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color:      AppColors.primaryDark.withValues(alpha: 0.32),
            blurRadius: 12,
            offset:     const Offset(0, 5),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor:     Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text('Get Report', style: AppTextStyles.buttonLabel.copyWith(fontSize: 15)),
      ),
    );
  }
}
