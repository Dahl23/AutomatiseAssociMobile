import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../domain/entities/fine.dart';

enum FinePaymentFilter { all, unpaid, paid }

class FinesScreen extends ConsumerStatefulWidget {
  const FinesScreen({super.key});

  @override
  ConsumerState<FinesScreen> createState() => _FinesScreenState();
}

class _FinesScreenState extends ConsumerState<FinesScreen> {
  FinePaymentFilter _paymentFilter = FinePaymentFilter.unpaid;
  String? _memberId;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);
    final fines = data.fines.where((fine) {
      final matchesPayment = switch (_paymentFilter) {
        FinePaymentFilter.all => true,
        FinePaymentFilter.unpaid => !fine.isPaid,
        FinePaymentFilter.paid => fine.isPaid,
      };
      final matchesMember = _memberId == null || fine.memberId == _memberId;
      return matchesPayment && matchesMember;
    }).toList();
    final total = fines.fold(0.0, (sum, fine) => sum + fine.amount);

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(appDataControllerProvider).load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          SegmentedButton<FinePaymentFilter>(
            segments: const [
              ButtonSegment(
                value: FinePaymentFilter.unpaid,
                icon: Icon(Icons.warning_amber_rounded),
                label: Text('Non paye'),
              ),
              ButtonSegment(
                value: FinePaymentFilter.paid,
                icon: Icon(Icons.check_circle_rounded),
                label: Text('Paye'),
              ),
              ButtonSegment(
                value: FinePaymentFilter.all,
                icon: Icon(Icons.list_rounded),
                label: Text('Tout'),
              ),
            ],
            selected: {_paymentFilter},
            onSelectionChanged: (value) {
              setState(() => _paymentFilter = value.first);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _memberId,
            decoration: const InputDecoration(
              labelText: 'Filtrer par membre',
              prefixIcon: Icon(Icons.person_search_rounded),
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Tous les membres'),
              ),
              ...data.members.map(
                (member) => DropdownMenuItem<String?>(
                  value: member.id,
                  child: Text(member.name),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _memberId = value),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long_rounded),
              title: const Text('Total affiche'),
              trailing: Text(
                AppFormatters.money(total),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (fines.isEmpty)
            const EmptyState(
              icon: Icons.verified_rounded,
              title: 'Aucune amende',
              message: 'Les amendes de retard et absence apparaitront ici.',
            )
          else
            ...fines.map((fine) => _FineTile(fine: fine)),
        ],
      ),
    );
  }
}

class _FineTile extends ConsumerWidget {
  const _FineTile({required this.fine});

  final Fine fine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final meeting = data.meetingById(fine.meetingId);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: CircleAvatar(
          backgroundColor: fine.isPaid
              ? Colors.green.withValues(alpha: 0.16)
              : colorScheme.errorContainer,
          foregroundColor: fine.isPaid
              ? Colors.green.shade800
              : colorScheme.error,
          child: Icon(
            fine.isPaid
                ? Icons.check_circle_rounded
                : Icons.warning_amber_rounded,
          ),
        ),
        title: Text(data.memberName(fine.memberId)),
        subtitle: Text(
          '${fine.type.label} - ${meeting == null ? AppFormatters.shortDate(fine.date) : AppFormatters.shortDate(meeting.date)}',
        ),
        trailing: Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppFormatters.money(fine.amount),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            IconButton(
              tooltip: fine.isPaid ? 'Marquer non paye' : 'Marquer comme paye',
              onPressed: () => ref
                  .read(appDataControllerProvider)
                  .markFinePaid(fine.id, isPaid: !fine.isPaid),
              icon: Icon(
                fine.isPaid ? Icons.undo_rounded : Icons.done_all_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
