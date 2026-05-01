import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../domain/entities/contribution.dart';
import '../../../members/presentation/providers/app_data_controller.dart';
import '../../../members/presentation/screens/member_form_screen.dart';

class ContributionFormScreen extends ConsumerStatefulWidget {
  const ContributionFormScreen({
    this.contribution,
    this.initialMemberId,
    super.key,
  });

  final Contribution? contribution;
  final String? initialMemberId;

  @override
  ConsumerState<ContributionFormScreen> createState() =>
      _ContributionFormScreenState();
}

class _ContributionFormScreenState
    extends ConsumerState<ContributionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _commentController = TextEditingController();
  String? _memberId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  bool get _isEditing => widget.contribution != null;

  @override
  void initState() {
    super.initState();
    final contribution = widget.contribution;
    if (contribution != null) {
      _memberId = contribution.memberId;
      _amountController.text = contribution.amount.toStringAsFixed(0);
      _commentController.text = contribution.comment ?? '';
      _date = contribution.date;
    } else {
      _memberId = widget.initialMemberId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(appDataControllerProvider);

    if (data.members.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cotisation')),
        body: EmptyState(
          icon: Icons.groups_rounded,
          title: 'Aucun membre',
          message: 'Ajoutez un membre avant d enregistrer une cotisation.',
          action: FilledButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MemberFormScreen()),
            ),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Ajouter membre'),
          ),
        ),
      );
    }

    final selectedMemberId =
        data.members.any((member) => member.id == _memberId) ? _memberId : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier cotisation' : 'Ajouter cotisation'),
      ),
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
                    .map(
                      (member) => DropdownMenuItem(
                        value: member.id,
                        child: Text(member.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _memberId = value),
                validator: (value) {
                  if (value == null) {
                    return 'Selectionnez un membre';
                  }
                  return null;
                },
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
                  labelText: 'Montant cotise',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: _amountValidator,
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_rounded),
                title: const Text('Date de cotisation'),
                subtitle: Text(AppFormatters.date(_date)),
                trailing: const Icon(Icons.edit_calendar_rounded),
                onTap: _pickDate,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Commentaire',
                  alignLabelWithHint: true,
                ),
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

  String? _amountValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Montant requis';
    }
    if (AppFormatters.parseAmount(value) <= 0) {
      return 'Montant invalide';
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
      final amount = AppFormatters.parseAmount(_amountController.text);
      final comment = _commentController.text.trim();
      final controller = ref.read(appDataControllerProvider);
      if (_isEditing) {
        await controller.updateContribution(
          widget.contribution!.copyWith(
            memberId: _memberId,
            amount: amount,
            date: _date,
            comment: comment.isEmpty ? null : comment,
            clearComment: comment.isEmpty,
          ),
        );
      } else {
        await controller.addContribution(
          memberId: _memberId!,
          amount: amount,
          date: _date,
          comment: comment,
        );
      }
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
