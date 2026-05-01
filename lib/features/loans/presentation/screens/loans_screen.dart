import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../domain/entities/loan.dart';
import '../../domain/entities/repayment.dart';
import 'loan_form_screen.dart';
import 'repayment_form_screen.dart';

class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: data.members.isEmpty
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LoanFormScreen(),
                        ),
                      ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Credit'),
              ),
              OutlinedButton.icon(
                onPressed:
                    data.loans.where((loan) {
                      return data.remainingForLoan(loan.id) > 0;
                    }).isEmpty
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RepaymentFormScreen(),
                        ),
                      ),
                icon: const Icon(Icons.payments_rounded),
                label: const Text('Remboursement'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.credit_score_rounded),
                  title: const Text('Credits en cours'),
                  trailing: Text(
                    AppFormatters.money(data.outstandingLoans),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.payments_rounded),
                  title: const Text('Total rembourse'),
                  trailing: Text(
                    AppFormatters.money(data.totalRepaid),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Credits', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (data.loans.isEmpty)
            EmptyState(
              icon: Icons.credit_card_rounded,
              title: 'Aucun credit',
              message: 'Ajoutez un credit pour suivre les remboursements.',
              action: data.members.isEmpty
                  ? null
                  : FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LoanFormScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Ajouter'),
                    ),
            )
          else
            ...data.loans.map((loan) => _LoanTile(loan: loan)),
          const SizedBox(height: 18),
          Text(
            'Remboursements recents',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (data.repayments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Aucun remboursement enregistre.'),
            )
          else
            ...data.repayments
                .take(5)
                .map((repayment) => _RepaymentTile(repayment: repayment)),
        ],
      ),
    );
  }
}

class _LoanTile extends ConsumerWidget {
  const _LoanTile({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final remaining = data.remainingForLoan(loan.id);
    final repaid = loan.amount - remaining;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: CircleAvatar(
          backgroundColor: remaining > 0
              ? colorScheme.primaryContainer
              : colorScheme.tertiaryContainer,
          child: Icon(
            remaining > 0 ? Icons.credit_card_rounded : Icons.check_rounded,
          ),
        ),
        title: Text(data.memberName(loan.memberId)),
        subtitle: Text(
          'Reste ${AppFormatters.money(remaining)} - rembourse ${AppFormatters.money(repaid)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(label: Text(loan.status.label)),
            PopupMenuButton<_LoanAction>(
              onSelected: (action) => _handleAction(context, ref, action),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _LoanAction.repay,
                  child: ListTile(
                    leading: Icon(Icons.payments_rounded),
                    title: Text('Rembourser'),
                  ),
                ),
                PopupMenuItem(
                  value: _LoanAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_rounded),
                    title: Text('Modifier'),
                  ),
                ),
                PopupMenuItem(
                  value: _LoanAction.delete,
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
    _LoanAction action,
  ) async {
    switch (action) {
      case _LoanAction.repay:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RepaymentFormScreen(
              initialMemberId: loan.memberId,
              initialLoanId: loan.id,
            ),
          ),
        );
      case _LoanAction.edit:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => LoanFormScreen(loan: loan)));
      case _LoanAction.delete:
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Supprimer ce credit ?'),
            content: const Text(
              'Les remboursements lies seront aussi supprimes.',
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
          await ref.read(appDataControllerProvider).deleteLoan(loan.id);
        }
    }
  }
}

class _RepaymentTile extends ConsumerWidget {
  const _RepaymentTile({required this.repayment});

  final Repayment repayment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final loan = data.loanById(repayment.loanId);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: const CircleAvatar(child: Icon(Icons.payments_rounded)),
        title: Text(
          loan == null ? 'Credit supprime' : data.memberName(loan.memberId),
        ),
        subtitle: Text(AppFormatters.date(repayment.date)),
        trailing: Text(
          AppFormatters.money(repayment.amount),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}

enum _LoanAction { repay, edit, delete }
