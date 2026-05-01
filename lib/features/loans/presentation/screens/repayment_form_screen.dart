import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../domain/entities/loan.dart';

class RepaymentFormScreen extends ConsumerStatefulWidget {
  const RepaymentFormScreen({
    this.initialMemberId,
    this.initialLoanId,
    super.key,
  });

  final String? initialMemberId;
  final String? initialLoanId;

  @override
  ConsumerState<RepaymentFormScreen> createState() =>
      _RepaymentFormScreenState();
}

class _RepaymentFormScreenState extends ConsumerState<RepaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String? _memberId;
  String? _loanId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _memberId = widget.initialMemberId;
    _loanId = widget.initialLoanId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);
    final openLoans = data.loans.where((loan) {
      return data.remainingForLoan(loan.id) > 0;
    }).toList();

    if (openLoans.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Remboursement')),
        body: const EmptyState(
          icon: Icons.check_circle_rounded,
          title: 'Aucun credit en cours',
          message: 'Il n y a pas de solde a rembourser pour le moment.',
        ),
      );
    }

    final memberLoans = openLoans.where((loan) {
      return _memberId == null || loan.memberId == _memberId;
    }).toList();
    final selectedMemberId =
        data.members.any((member) => member.id == _memberId) ? _memberId : null;
    final selectedLoanId = memberLoans.any((loan) => loan.id == _loanId)
        ? _loanId
        : null;
    final selectedLoan = selectedLoanId == null
        ? null
        : data.loanById(selectedLoanId);
    final remaining = selectedLoan == null
        ? 0.0
        : data.remainingForLoan(selectedLoan.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter remboursement')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedMemberId,
                decoration: const InputDecoration(
                  labelText: 'Membre',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                items: data.members
                    .where(
                      (member) => openLoans.any((loan) {
                        return loan.memberId == member.id;
                      }),
                    )
                    .map(
                      (member) => DropdownMenuItem(
                        value: member.id,
                        child: Text(member.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _memberId = value;
                    _loanId = null;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selectionnez un membre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: ValueKey('loan-$selectedMemberId-$selectedLoanId'),
                initialValue: selectedLoanId,
                decoration: const InputDecoration(
                  labelText: 'Credit associe',
                  prefixIcon: Icon(Icons.credit_card_rounded),
                ),
                items: memberLoans
                    .map(
                      (loan) => DropdownMenuItem(
                        value: loan.id,
                        child: Text(
                          _loanLabel(loan, data.remainingForLoan(loan.id)),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _loanId = value),
                validator: (value) {
                  if (value == null) {
                    return 'Selectionnez un credit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.account_balance_wallet_rounded),
                  title: const Text('Solde restant'),
                  trailing: Text(
                    AppFormatters.money(remaining),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9\s,.]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Montant rembourse',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) => _amountValidator(value, remaining),
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_rounded),
                title: const Text('Date'),
                subtitle: Text(AppFormatters.date(_date)),
                trailing: const Icon(Icons.edit_calendar_rounded),
                onTap: _pickDate,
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

  String _loanLabel(Loan loan, double remaining) {
    return '${AppFormatters.shortDate(loan.date)} - reste ${AppFormatters.money(remaining)}';
  }

  String? _amountValidator(String? value, double remaining) {
    if (value == null || value.trim().isEmpty) {
      return 'Montant requis';
    }
    final amount = AppFormatters.parseAmount(value);
    if (amount <= 0) {
      return 'Montant invalide';
    }
    if (amount > remaining) {
      return 'Le montant depasse le solde';
    }
    return null;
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
    try {
      await ref
          .read(appDataControllerProvider)
          .addRepayment(
            loanId: _loanId!,
            amount: AppFormatters.parseAmount(_amountController.text),
            date: _date,
          );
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
