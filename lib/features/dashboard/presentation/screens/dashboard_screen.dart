import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../members/presentation/providers/app_data_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataControllerProvider);
    final activities = data.recentActivities();

    if (data.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(appDataControllerProvider).load(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text('Vue generale', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 560;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: wide ? 4 : 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: wide ? 1.6 : 1.18,
                children: [
                  _StatCard(
                    icon: Icons.groups_rounded,
                    label: 'Membres',
                    value: data.members.length.toString(),
                  ),
                  _StatCard(
                    icon: Icons.savings_rounded,
                    label: 'Epargne globale',
                    value: AppFormatters.money(data.totalContributions),
                  ),
                  _StatCard(
                    icon: Icons.credit_card_rounded,
                    label: 'Total credits',
                    value: AppFormatters.money(data.totalLoaned),
                  ),
                  _StatCard(
                    icon: Icons.credit_score_rounded,
                    label: 'Credits en cours',
                    value: AppFormatters.money(data.outstandingLoans),
                  ),
                  _StatCard(
                    icon: Icons.verified_rounded,
                    label: 'Amendes collectees',
                    value: AppFormatters.money(data.totalFinesPaid),
                  ),
                  _StatCard(
                    icon: Icons.warning_amber_rounded,
                    label: 'Amendes non payees',
                    value: AppFormatters.money(data.totalFinesUnpaid),
                  ),
                  _StatCard(
                    icon: Icons.cancel_rounded,
                    label: 'Absences',
                    value: data.absenceCount.toString(),
                  ),
                  _StatCard(
                    icon: Icons.schedule_rounded,
                    label: 'Retards',
                    value: data.lateCount.toString(),
                  ),
                  _StatCard(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Caisse estimee',
                    value: AppFormatters.money(data.estimatedCash),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Dernieres operations',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Actualiser',
                onPressed: () => ref.read(appDataControllerProvider).load(),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (activities.isEmpty)
            const _QuietPanel(
              icon: Icons.receipt_long_rounded,
              title: 'Aucune operation',
              message:
                  'Les cotisations, credits et remboursements apparaitront ici.',
            )
          else
            ...activities.map((activity) => _ActivityTile(activity: activity)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.primary),
            const Spacer(),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final RecentActivity activity;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = switch (activity.kind) {
      RecentActivityKind.contribution => Icons.savings_rounded,
      RecentActivityKind.loan => Icons.credit_card_rounded,
      RecentActivityKind.repayment => Icons.payments_rounded,
      RecentActivityKind.fine => Icons.warning_amber_rounded,
    };
    final amountPrefix = activity.kind == RecentActivityKind.loan ? '-' : '+';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        tileColor: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(activity.title),
        subtitle: Text(
          '${activity.subtitle} - ${AppFormatters.shortDate(activity.date)}',
        ),
        trailing: Text(
          '$amountPrefix ${AppFormatters.money(activity.amount)}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}

class _QuietPanel extends StatelessWidget {
  const _QuietPanel({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
