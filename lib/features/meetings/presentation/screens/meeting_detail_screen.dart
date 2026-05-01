import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../attendance/domain/entities/attendance.dart';
import '../../../attendance/presentation/screens/attendance_screen.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../../pdf_export/data/services/pdf_export_service.dart';
import 'meeting_form_screen.dart';

class MeetingDetailScreen extends ConsumerWidget {
  const MeetingDetailScreen({required this.meetingId, super.key});

  final String meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final meeting = data.meetingById(meetingId);

    if (meeting == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reunion')),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'Reunion introuvable',
          message: 'Cette reunion n existe plus dans la base locale.',
        ),
      );
    }

    final attendances = data.attendancesForMeeting(meeting.id);
    final fines = data.finesForMeeting(meeting.id);
    final present = attendances
        .where((item) => item.status == AttendanceStatus.present)
        .length;
    final late = attendances
        .where((item) => item.status == AttendanceStatus.late)
        .length;
    final absent = attendances
        .where((item) => item.status == AttendanceStatus.absent)
        .length;
    final contributed = attendances.where((item) => item.contributed).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail reunion'),
        actions: [
          IconButton(
            tooltip: 'Exporter PDF',
            onPressed: () => PdfExportService.shareMeetingReport(
              data: ref.read(appDataControllerProvider),
              meeting: meeting,
            ),
            icon: const Icon(Icons.picture_as_pdf_rounded),
          ),
          IconButton(
            tooltip: 'Modifier',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MeetingFormScreen(meeting: meeting),
              ),
            ),
            icon: const Icon(Icons.edit_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(appDataControllerProvider).load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_note_rounded),
                title: Text(AppFormatters.date(meeting.date)),
                subtitle: Text('Heure prevue ${meeting.expectedTime}'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AttendanceScreen(meeting: meeting),
                ),
              ),
              icon: const Icon(Icons.fact_check_rounded),
              label: const Text('Prendre la presence'),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.6,
              children: [
                _Stat(label: 'Presents', value: '$present'),
                _Stat(label: 'Retards', value: '$late'),
                _Stat(label: 'Absents', value: '$absent'),
                _Stat(label: 'Ont cotise', value: '$contributed'),
              ],
            ),
            const SizedBox(height: 18),
            Text('Presences', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (attendances.isEmpty)
              const Text('Aucune presence validee.')
            else
              ...attendances.map((attendance) {
                return _AttendanceRow(attendance: attendance);
              }),
            const SizedBox(height: 18),
            Text('Amendes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (fines.isEmpty)
              const Text('Aucune amende pour cette reunion.')
            else
              ...fines.map((fine) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    tileColor: Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    leading: Icon(
                      fine.isPaid
                          ? Icons.check_circle_rounded
                          : Icons.warning_amber_rounded,
                    ),
                    title: Text(data.memberName(fine.memberId)),
                    subtitle: Text(fine.type.label),
                    trailing: Text(AppFormatters.money(fine.amount)),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceRow extends ConsumerWidget {
  const _AttendanceRow({required this.attendance});

  final Attendance attendance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final color = switch (attendance.status) {
      AttendanceStatus.present => Colors.green,
      AttendanceStatus.late => Colors.amber.shade800,
      AttendanceStatus.absent => Theme.of(context).colorScheme.error,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          foregroundColor: color,
          child: const Icon(Icons.person_rounded),
        ),
        title: Text(data.memberName(attendance.memberId)),
        subtitle: Text(attendance.contributed ? 'Cotise' : 'Non cotise'),
        trailing: Text(attendance.status.label),
      ),
    );
  }
}
