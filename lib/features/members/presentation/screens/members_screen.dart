import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../domain/entities/member.dart';
import '../providers/app_data_controller.dart';
import '../widgets/member_avatar.dart';
import 'member_detail_screen.dart';
import 'member_form_screen.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);
    final members = data.members.where((member) {
      return member.name.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(appDataControllerProvider).load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un membre',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Effacer',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          if (members.isEmpty)
            EmptyState(
              icon: Icons.groups_rounded,
              title: data.members.isEmpty ? 'Aucun membre' : 'Aucun resultat',
              message: data.members.isEmpty
                  ? 'Ajoutez le premier membre de l association.'
                  : 'Essayez un autre nom.',
              action: data.members.isEmpty
                  ? FilledButton.icon(
                      onPressed: () => _openForm(context),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Ajouter'),
                    )
                  : null,
            )
          else
            ...members.map((member) => _MemberTile(member: member)),
        ],
      ),
    );
  }

  void _openForm(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MemberFormScreen()));
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final total = data.totalContributedForMember(member.id);
    final remaining = data.remainingForMember(member.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: MemberAvatar(member: member),
        title: Text(member.name),
        subtitle: Text(
          '${member.phone} - ${AppFormatters.money(total)} cotises',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (remaining > 0)
              Text(
                AppFormatters.money(remaining),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            PopupMenuButton<_MemberAction>(
              onSelected: (action) => _handleAction(context, ref, action),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _MemberAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_rounded),
                    title: Text('Modifier'),
                  ),
                ),
                PopupMenuItem(
                  value: _MemberAction.delete,
                  child: ListTile(
                    leading: Icon(Icons.delete_outline_rounded),
                    title: Text('Supprimer'),
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MemberDetailScreen(memberId: member.id),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _MemberAction action,
  ) async {
    switch (action) {
      case _MemberAction.edit:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => MemberFormScreen(member: member)),
        );
      case _MemberAction.delete:
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Supprimer ce membre ?'),
            content: const Text(
              'Ses cotisations, credits et remboursements seront aussi supprimes.',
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
          await ref.read(appDataControllerProvider).deleteMember(member.id);
        }
    }
  }
}

enum _MemberAction { edit, delete }
