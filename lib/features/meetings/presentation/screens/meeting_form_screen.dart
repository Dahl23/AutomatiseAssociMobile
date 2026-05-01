import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/meeting.dart';
import '../../../members/presentation/providers/app_data_controller.dart';

class MeetingFormScreen extends ConsumerStatefulWidget {
  const MeetingFormScreen({this.meeting, super.key});

  final Meeting? meeting;

  @override
  ConsumerState<MeetingFormScreen> createState() => _MeetingFormScreenState();
}

class _MeetingFormScreenState extends ConsumerState<MeetingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _timeController = TextEditingController(text: '12:00');
  DateTime _date = DateTime.now();
  bool _saving = false;

  bool get _isEditing => widget.meeting != null;

  @override
  void initState() {
    super.initState();
    final meeting = widget.meeting;
    if (meeting != null) {
      _date = meeting.date;
      _timeController.text = meeting.expectedTime;
    }
  }

  @override
  void dispose() {
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier reunion' : 'Nouvelle reunion'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_rounded),
                title: const Text('Date'),
                subtitle: Text(AppFormatters.date(_date)),
                trailing: const Icon(Icons.edit_calendar_rounded),
                onTap: _pickDate,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _timeController,
                keyboardType: TextInputType.datetime,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
                  LengthLimitingTextInputFormatter(5),
                ],
                decoration: const InputDecoration(
                  labelText: 'Heure prevue',
                  prefixIcon: Icon(Icons.schedule_rounded),
                  hintText: '12:00',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Heure requise';
                  }
                  if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(value.trim())) {
                    return 'Format attendu HH:mm';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_rounded),
                label: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    final controller = ref.read(appDataControllerProvider);
    if (_isEditing) {
      await controller.updateMeeting(
        widget.meeting!.copyWith(
          date: _date,
          expectedTime: _timeController.text.trim(),
        ),
      );
    } else {
      await controller.addMeeting(
        date: _date,
        expectedTime: _timeController.text.trim(),
      );
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
