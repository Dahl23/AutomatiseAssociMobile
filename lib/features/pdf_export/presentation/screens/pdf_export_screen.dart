import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../members/presentation/providers/app_data_controller.dart';
import '../../data/services/pdf_export_service.dart';

class PdfExportScreen extends ConsumerStatefulWidget {
  const PdfExportScreen({super.key});

  @override
  ConsumerState<PdfExportScreen> createState() => _PdfExportScreenState();
}

class _PdfExportScreenState extends ConsumerState<PdfExportScreen> {
  String? _memberId;
  bool _exporting = false;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _ExportCard(
          icon: Icons.assessment_rounded,
          title: 'Rapport global',
          subtitle: 'Membres, cotisations, credits, amendes et operations.',
          action: FilledButton.icon(
            onPressed: _exporting ? null : _exportGlobal,
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text('Exporter global'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person_search_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Rapport individuel',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _memberId,
                  decoration: const InputDecoration(
                    labelText: 'Membre',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  items: data.members.map((member) {
                    return DropdownMenuItem(
                      value: member.id,
                      child: Text(member.name),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _memberId = value),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _exporting || _memberId == null
                      ? null
                      : _exportMember,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Exporter membre'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportGlobal() async {
    setState(() => _exporting = true);
    try {
      await PdfExportService.shareGlobalReport(
        data: ref.read(appDataControllerProvider),
      );
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  Future<void> _exportMember() async {
    final data = ref.read(appDataControllerProvider);
    final member = data.memberById(_memberId!);
    if (member == null) {
      return;
    }

    setState(() => _exporting = true);
    try {
      await PdfExportService.shareMemberReport(data: data, member: member);
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }
}

class _ExportCard extends StatelessWidget {
  const _ExportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(subtitle),
            const SizedBox(height: 14),
            action,
          ],
        ),
      ),
    );
  }
}
