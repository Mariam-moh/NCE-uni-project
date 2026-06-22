// lib/features/monitor/presentation/screens/report_total_students_screen.dart
// Wired: GET /monitor/exam-report/{examId}/students  (all)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../di/injection.dart';
import '../../../../repositories/monitor_repository.dart';
import '../widgets/report_students_view.dart';

class ReportTotalStudentsScreen extends StatelessWidget {
  const ReportTotalStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final examId = _examId(context) ?? 0;
    return BlocProvider(
      create: (_) => getIt<MonitorBloc>(),
      child: ReportStudentsView(
        title: 'All Students',
        filter: StudentReportFilter.all,
        examId: examId,
      ),
    );
  }

  int? _examId(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) return args;
    if (args is Map) return args['examId'] as int?;
    return null;
  }
}
