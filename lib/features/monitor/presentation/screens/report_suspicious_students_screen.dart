// Wired: GET /monitor/exam-report/{examId}/students?type=suspicious

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../di/injection.dart';
import '../../../../repositories/monitor_repository.dart';
import '../widgets/report_students_view.dart';

class ReportSuspiciousStudentsScreen extends StatelessWidget {
  const ReportSuspiciousStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final examId =
        (args is int ? args : (args is Map ? args['examId'] : null)) as int? ??
            0;

    return BlocProvider(
      create: (_) => getIt<MonitorBloc>(),
      child: ReportStudentsView(
        title: 'Suspicious Students',
        filter: StudentReportFilter.suspicious,
        examId: examId,
      ),
    );
  }
}
