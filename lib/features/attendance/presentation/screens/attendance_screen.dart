import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../../meetings/domain/entities/meeting.dart';
import '../../domain/entities/attendance.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({required this.meeting, super.key});

  final Meeting meeting;

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  final Map<String, AttendanceStatus> _statuses = {};
  final Map<String, bool> _contributed = {};
  bool _initialized = false;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);
    final members = data.members;

    if (!_initialized && !data.isLoading) {
      _initialize(members, data.attendancesForMeeting(widget.meeting.id));
    }

    if (data.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (members.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Presence')),
        body: const EmptyState(
          icon: Icons.groups_rounded,
          title: 'Aucun membre',
          message: 'Ajoutez des membres avant de valider une presence.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Presence')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: const Text('Valider la presence'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_note_rounded),
              title: Text(AppFormatters.date(widget.meeting.date)),
              subtitle: Text('Heure prevue ${widget.meeting.expectedTime}'),
            ),
          ),
          const SizedBox(height: 12),
          ...members.map(
            (member) => _AttendanceMemberTile(
              member: member,
              status: _statuses[member.id] ?? AttendanceStatus.present,
              contributed: _contributed[member.id] ?? false,
              onStatusChanged: (status) {
                setState(() => _statuses[member.id] = status);
              },
              onContributedChanged: (value) {
                setState(() => _contributed[member.id] = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _initialize(List<Member> members, List<Attendance> attendances) {
    final byMember = {
      for (final attendance in attendances) attendance.memberId: attendance,
    };
    for (final member in members) {
      final attendance = byMember[member.id];
      _statuses[member.id] = attendance?.status ?? AttendanceStatus.present;
      _contributed[member.id] = attendance?.contributed ?? false;
    }
    _initialized = true;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final members = ref.read(appDataControllerProvider).members;
      final inputs = members.map((member) {
        return AttendanceInput(
          memberId: member.id,
          status: _statuses[member.id] ?? AttendanceStatus.present,
          contributed: _contributed[member.id] ?? false,
        );
      }).toList();
      await ref
          .read(appDataControllerProvider)
          .validateAttendance(meeting: widget.meeting, inputs: inputs);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on AppException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}

class _AttendanceMemberTile extends StatelessWidget {
  const _AttendanceMemberTile({
    required this.member,
    required this.status,
    required this.contributed,
    required this.onStatusChanged,
    required this.onContributedChanged,
  });

  final Member member;
  final AttendanceStatus status;
  final bool contributed;
  final ValueChanged<AttendanceStatus> onStatusChanged;
  final ValueChanged<bool> onContributedChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              SegmentedButton<AttendanceStatus>(
                segments: [
                  ButtonSegment(
                    value: AttendanceStatus.present,
                    icon: Icon(
                      Icons.check_circle_rounded,
                      color: Colors.green.shade700,
                    ),
                    label: const Text('Present'),
                  ),
                  ButtonSegment(
                    value: AttendanceStatus.late,
                    icon: Icon(
                      Icons.schedule_rounded,
                      color: Colors.amber.shade800,
                    ),
                    label: const Text('Retard'),
                  ),
                  ButtonSegment(
                    value: AttendanceStatus.absent,
                    icon: Icon(Icons.cancel_rounded, color: colorScheme.error),
                    label: const Text('Absent'),
                  ),
                ],
                selected: {status},
                onSelectionChanged: (values) => onStatusChanged(values.first),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: contributed,
                onChanged: (value) => onContributedChanged(value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Cotise pendant cette reunion'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
