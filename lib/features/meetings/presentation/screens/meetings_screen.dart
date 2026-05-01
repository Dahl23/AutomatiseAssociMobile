import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../attendance/domain/entities/attendance.dart';
import '../../../attendance/presentation/screens/attendance_screen.dart';
import '../../../pdf_export/data/services/pdf_export_service.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../domain/entities/meeting.dart';
import 'meeting_form_screen.dart';
import 'meeting_detail_screen.dart';

class MeetingsScreen extends ConsumerWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(appDataControllerProvider).load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MeetingFormScreen()),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Creer une reunion'),
          ),
          const SizedBox(height: 16),
          if (data.meetings.isEmpty)
            const EmptyState(
              icon: Icons.event_note_rounded,
              title: 'Aucune reunion',
              message: 'Creez une reunion pour prendre les presences.',
            )
          else
            ...data.meetings.map((meeting) => _MeetingTile(meeting: meeting)),
        ],
      ),
    );
  }
}

class _MeetingTile extends ConsumerWidget {
  const _MeetingTile({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final attendances = data.attendancesForMeeting(meeting.id);
    final absences = attendances
        .where((item) => item.status == AttendanceStatus.absent)
        .length;
    final late = attendances
        .where((item) => item.status == AttendanceStatus.late)
        .length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: const CircleAvatar(child: Icon(Icons.event_note_rounded)),
        title: Text(AppFormatters.date(meeting.date)),
        subtitle: Text(
          '${meeting.expectedTime} - ${attendances.length} presences - $late retards - $absences absences',
        ),
        trailing: PopupMenuButton<_MeetingAction>(
          onSelected: (action) => _handleAction(context, ref, action),
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: _MeetingAction.attendance,
              child: ListTile(
                leading: Icon(Icons.fact_check_rounded),
                title: Text('Presence'),
              ),
            ),
            PopupMenuItem(
              value: _MeetingAction.export,
              child: ListTile(
                leading: Icon(Icons.picture_as_pdf_rounded),
                title: Text('Exporter PDF'),
              ),
            ),
            PopupMenuItem(
              value: _MeetingAction.edit,
              child: ListTile(
                leading: Icon(Icons.edit_rounded),
                title: Text('Modifier'),
              ),
            ),
            PopupMenuItem(
              value: _MeetingAction.delete,
              child: ListTile(
                leading: Icon(Icons.delete_outline_rounded),
                title: Text('Supprimer'),
              ),
            ),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MeetingDetailScreen(meetingId: meeting.id),
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _MeetingAction action,
  ) async {
    switch (action) {
      case _MeetingAction.attendance:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => AttendanceScreen(meeting: meeting)),
        );
      case _MeetingAction.export:
        await PdfExportService.shareMeetingReport(
          data: ref.read(appDataControllerProvider),
          meeting: meeting,
        );
      case _MeetingAction.edit:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MeetingFormScreen(meeting: meeting),
          ),
        );
      case _MeetingAction.delete:
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Supprimer cette reunion ?'),
            content: const Text(
              'Les presences et amendes liees seront aussi supprimees.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await ref.read(appDataControllerProvider).deleteMeeting(meeting.id);
        }
    }
  }
}

enum _MeetingAction { attendance, export, edit, delete }
