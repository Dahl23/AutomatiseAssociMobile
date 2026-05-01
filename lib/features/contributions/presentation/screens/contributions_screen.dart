import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../domain/entities/contribution.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import 'contribution_form_screen.dart';

enum _ContributionFilter { all, month, date }

class ContributionsScreen extends ConsumerStatefulWidget {
  const ContributionsScreen({super.key});

  @override
  ConsumerState<ContributionsScreen> createState() =>
      _ContributionsScreenState();
}

class _ContributionsScreenState extends ConsumerState<ContributionsScreen> {
  _ContributionFilter _filter = _ContributionFilter.all;
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);
    final contributions = data.contributions.where(_matchesFilter).toList();
    final total = contributions.fold(0.0, (sum, item) => sum + item.amount);

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(appDataControllerProvider).load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Tout'),
                selected: _filter == _ContributionFilter.all,
                onSelected: (_) {
                  setState(() => _filter = _ContributionFilter.all);
                },
              ),
              ChoiceChip(
                label: Text(AppFormatters.month(DateTime.now())),
                selected: _filter == _ContributionFilter.month,
                onSelected: (_) {
                  setState(() => _filter = _ContributionFilter.month);
                },
              ),
              ChoiceChip(
                avatar: const Icon(Icons.event_rounded, size: 18),
                label: Text(AppFormatters.shortDate(_selectedDate)),
                selected: _filter == _ContributionFilter.date,
                onSelected: (_) => _pickFilterDate(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.savings_rounded),
              title: const Text('Total affiche'),
              trailing: Text(
                AppFormatters.money(total),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (contributions.isEmpty)
            EmptyState(
              icon: Icons.savings_rounded,
              title: 'Aucune cotisation',
              message: 'Enregistrez une cotisation pour alimenter la caisse.',
              action: data.members.isEmpty
                  ? null
                  : FilledButton.icon(
                      onPressed: () => _openForm(context),
                      icon: const Icon(Icons.add_card_rounded),
                      label: const Text('Ajouter'),
                    ),
            )
          else
            ...contributions.map(
              (contribution) => _ContributionTile(contribution: contribution),
            ),
        ],
      ),
    );
  }

  bool _matchesFilter(Contribution contribution) {
    return switch (_filter) {
      _ContributionFilter.all => true,
      _ContributionFilter.month =>
        contribution.date.year == DateTime.now().year &&
            contribution.date.month == DateTime.now().month,
      _ContributionFilter.date =>
        contribution.date.year == _selectedDate.year &&
            contribution.date.month == _selectedDate.month &&
            contribution.date.day == _selectedDate.day,
    };
  }

  Future<void> _pickFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _filter = _ContributionFilter.date;
      });
    } else {
      setState(() => _filter = _ContributionFilter.date);
    }
  }

  void _openForm(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ContributionFormScreen()));
  }
}

class _ContributionTile extends ConsumerWidget {
  const _ContributionTile({required this.contribution});

  final Contribution contribution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: const CircleAvatar(child: Icon(Icons.savings_rounded)),
        title: Text(data.memberName(contribution.memberId)),
        subtitle: Text(AppFormatters.date(contribution.date)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppFormatters.money(contribution.amount),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            PopupMenuButton<_ContributionAction>(
              onSelected: (action) => _handleAction(context, ref, action),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _ContributionAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_rounded),
                    title: Text('Modifier'),
                  ),
                ),
                PopupMenuItem(
                  value: _ContributionAction.delete,
                  child: ListTile(
                    leading: Icon(Icons.delete_outline_rounded),
                    title: Text('Supprimer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _ContributionAction action,
  ) async {
    switch (action) {
      case _ContributionAction.edit:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ContributionFormScreen(contribution: contribution),
          ),
        );
      case _ContributionAction.delete:
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Supprimer la cotisation ?'),
            content: const Text(
              'Cette operation sera retiree de l historique.',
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
          await ref
              .read(appDataControllerProvider)
              .deleteContribution(contribution.id);
        }
    }
  }
}

enum _ContributionAction { edit, delete }
