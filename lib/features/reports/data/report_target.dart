import 'report_repository.dart';

/// Context passed via `GoRouterState.extra` to [SubmitReportScreen] so
/// the screen can render a personalised header (avatar initial, name)
/// and submit the right `reportable_type` / `reportable_id` pair.
class ReportTarget {
  final ReportableType type;
  final int id;
  final String name;

  const ReportTarget({
    required this.type,
    required this.id,
    required this.name,
  });
}
