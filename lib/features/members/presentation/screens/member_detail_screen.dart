import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../contributions/domain/entities/contribution.dart';
import '../../../contributions/presentation/screens/contribution_form_screen.dart';
import '../../../fines/domain/entities/fine.dart';
import '../../../loans/domain/entities/loan.dart';
import '../../../loans/domain/entities/repayment.dart';
import '../../../loans/presentation/screens/loan_form_screen.dart';
import '../../../loans/presentation/screens/repayment_form_screen.dart';
import '../../../pdf_export/data/services/pdf_export_service.dart';
import '../../domain/entities/member.dart';
import '../providers/app_data_controller.dart';
import '../widgets/member_avatar.dart';
import 'member_form_screen.dart';

class MemberDetailScreen extends ConsumerWidget {
  const MemberDetailScreen({required this.memberId, super.key});

  final String memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final member = data.memberById(memberId);

    if (member == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Membre')),
        body: const EmptyState(
          icon: Icons.person_off_rounded,
          title: 'Membre introuvable',
          message: 'Ce membre n existe plus dans la base locale.',
        ),
      );
    }

    final contributions = data.contributionsForMember(member.id);
    final loans = data.loansForMember(member.id);
    final repayments = data.repaymentsForMember(member.id);
    final fines = data.finesForMember(member.id);
    final totalContributed = data.totalContributedForMember(member.id);
    final totalBorrowed = data.totalBorrowedForMember(member.id);
    final totalRepaid = data.totalRepaidForMember(member.id);
    final finesPaid = data.paidFinesForMember(member.id);
    final finesUnpaid = data.unpaidFinesForMember(member.id);
    final remaining = data.remainingForMember(member.id);
    final globalBalance = totalContributed + finesPaid - remaining;

    return Scaffold(
      appBar: AppBar(
        title: Text(member.name),
        actions: [
          IconButton(
            tooltip: 'Exporter PDF',
            onPressed: () => PdfExportService.shareMemberReport(
              data: ref.read(appDataControllerProvider),
              member: member,
            ),
            icon: const Icon(Icons.picture_as_pdf_rounded),
          ),
          IconButton(
            tooltip: 'Modifier',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MemberFormScreen(member: member),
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
            _MemberHeader(member: member),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ContributionFormScreen(initialMemberId: member.id),
                    ),
                  ),
                  icon: const Icon(Icons.add_card_rounded),
                  label: const Text('Cotisation'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          LoanFormScreen(initialMemberId: member.id),
                    ),
                  ),
                  icon: const Icon(Icons.credit_card_rounded),
                  label: const Text('Credit'),
                ),
                OutlinedButton.icon(
                  onPressed:
                      loans.any((loan) {
                        return data.remainingForLoan(loan.id) > 0;
                      })
                      ? () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                RepaymentFormScreen(initialMemberId: member.id),
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.payments_rounded),
                  label: const Text('Rembourser'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SummaryGrid(
              totalContributed: totalContributed,
              totalBorrowed: totalBorrowed,
              totalRepaid: totalRepaid,
              finesPaid: finesPaid,
              finesUnpaid: finesUnpaid,
              remaining: remaining,
              globalBalance: globalBalance,
            ),
            const SizedBox(height: 22),
            _SectionTitle(
              title: 'Cotisations',
              trailing: AppFormatters.money(totalContributed),
            ),
            if (contributions.isEmpty)
              const _InlineEmpty(message: 'Aucune cotisation pour ce membre.')
            else
              ...contributions.map(
                (item) => _ContributionRow(contribution: item),
              ),
            const SizedBox(height: 18),
            _SectionTitle(
              title: 'Credits',
              trailing: AppFormatters.money(totalBorrowed),
            ),
            if (loans.isEmpty)
              const _InlineEmpty(message: 'Aucun credit pour ce membre.')
            else
              ...loans.map((loan) => _LoanRow(loan: loan)),
            const SizedBox(height: 18),
            _SectionTitle(
              title: 'Remboursements',
              trailing: AppFormatters.money(totalRepaid),
            ),
            if (repayments.isEmpty)
              const _InlineEmpty(message: 'Aucun remboursement enregistre.')
            else
              ...repayments.map(
                (repayment) => _RepaymentRow(repayment: repayment),
              ),
            const SizedBox(height: 18),
            _SectionTitle(
              title: 'Amendes',
              trailing: AppFormatters.money(finesUnpaid),
            ),
            if (fines.isEmpty)
              const _InlineEmpty(message: 'Aucune amende pour ce membre.')
            else
              ...fines.map((fine) => _FineRow(fine: fine)),
          ],
        ),
      ),
    );
  }
}

class _MemberHeader extends StatelessWidget {
  const _MemberHeader({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            MemberAvatar(member: member, radius: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(member.phone),
                  const SizedBox(height: 4),
                  Text('Inscrit le ${AppFormatters.date(member.createdAt)}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.totalContributed,
    required this.totalBorrowed,
    required this.totalRepaid,
    required this.finesPaid,
    required this.finesUnpaid,
    required this.remaining,
    required this.globalBalance,
  });

  final double totalContributed;
  final double totalBorrowed;
  final double totalRepaid;
  final double finesPaid;
  final double finesUnpaid;
  final double remaining;
  final double globalBalance;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 560;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: wide ? 5 : 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: wide ? 1.5 : 1.25,
          children: [
            _MiniStat(
              label: 'Cotise',
              value: AppFormatters.money(totalContributed),
            ),
            _MiniStat(
              label: 'Emprunte',
              value: AppFormatters.money(totalBorrowed),
            ),
            _MiniStat(
              label: 'Rembourse',
              value: AppFormatters.money(totalRepaid),
            ),
            _MiniStat(
              label: 'Amendes payees',
              value: AppFormatters.money(finesPaid),
            ),
            _MiniStat(
              label: 'Amendes dues',
              value: AppFormatters.money(finesUnpaid),
            ),
            _MiniStat(label: 'Restant', value: AppFormatters.money(remaining)),
            _MiniStat(
              label: 'Solde global',
              value: AppFormatters.money(globalBalance),
            ),
          ],
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          Text(trailing, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _ContributionRow extends ConsumerWidget {
  const _ContributionRow({required this.contribution});

  final Contribution contribution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ActionTile(
      icon: Icons.savings_rounded,
      title: AppFormatters.money(contribution.amount),
      subtitle: AppFormatters.date(contribution.date),
      menu: PopupMenuButton<_ContributionAction>(
        onSelected: (action) async {
          switch (action) {
            case _ContributionAction.edit:
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ContributionFormScreen(contribution: contribution),
                ),
              );
            case _ContributionAction.delete:
              await ref
                  .read(appDataControllerProvider)
                  .deleteContribution(contribution.id);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: _ContributionAction.edit,
            child: Text('Modifier'),
          ),
          PopupMenuItem(
            value: _ContributionAction.delete,
            child: Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _LoanRow extends ConsumerWidget {
  const _LoanRow({required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final remaining = data.remainingForLoan(loan.id);

    return _ActionTile(
      icon: Icons.credit_card_rounded,
      title: AppFormatters.money(loan.amount),
      subtitle:
          '${loan.status.label} - reste ${AppFormatters.money(remaining)}',
      menu: PopupMenuButton<_LoanAction>(
        onSelected: (action) async {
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
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => LoanFormScreen(loan: loan)),
              );
            case _LoanAction.delete:
              await ref.read(appDataControllerProvider).deleteLoan(loan.id);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: _LoanAction.repay, child: Text('Rembourser')),
          PopupMenuItem(value: _LoanAction.edit, child: Text('Modifier')),
          PopupMenuItem(value: _LoanAction.delete, child: Text('Supprimer')),
        ],
      ),
    );
  }
}

class _RepaymentRow extends ConsumerWidget {
  const _RepaymentRow({required this.repayment});

  final Repayment repayment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ActionTile(
      icon: Icons.payments_rounded,
      title: AppFormatters.money(repayment.amount),
      subtitle: AppFormatters.date(repayment.date),
      menu: IconButton(
        tooltip: 'Supprimer',
        onPressed: () =>
            ref.read(appDataControllerProvider).deleteRepayment(repayment),
        icon: const Icon(Icons.delete_outline_rounded),
      ),
    );
  }
}

class _FineRow extends ConsumerWidget {
  const _FineRow({required this.fine});

  final Fine fine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final meeting = data.meetingById(fine.meetingId);

    return _ActionTile(
      icon: fine.isPaid ? Icons.check_circle_rounded : Icons.warning_rounded,
      title: AppFormatters.money(fine.amount),
      subtitle:
          '${fine.type.label} - ${meeting == null ? AppFormatters.shortDate(fine.date) : AppFormatters.shortDate(meeting.date)}',
      menu: IconButton(
        tooltip: fine.isPaid ? 'Marquer non paye' : 'Marquer comme paye',
        onPressed: () => ref
            .read(appDataControllerProvider)
            .markFinePaid(fine.id, isPaid: !fine.isPaid),
        icon: Icon(fine.isPaid ? Icons.undo_rounded : Icons.done_all_rounded),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.menu,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: menu,
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(message),
    );
  }
}

enum _ContributionAction { edit, delete }

enum _LoanAction { repay, edit, delete }
