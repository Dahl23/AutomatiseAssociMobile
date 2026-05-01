import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/member.dart';
import '../providers/app_data_controller.dart';

class MemberFormScreen extends ConsumerStatefulWidget {
  const MemberFormScreen({this.member, super.key});

  final Member? member;

  @override
  ConsumerState<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends ConsumerState<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime _createdAt = DateTime.now();
  String? _photoPath;
  bool _saving = false;

  bool get _isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    if (member != null) {
      _nameController.text = member.name;
      _phoneController.text = member.phone;
      _createdAt = member.createdAt;
      _photoPath = member.photoPath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier membre' : 'Ajouter membre'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundImage:
                          _photoPath == null || !File(_photoPath!).existsSync()
                          ? null
                          : FileImage(File(_photoPath!)),
                      child: _photoPath == null
                          ? const Icon(Icons.person_rounded, size: 42)
                          : null,
                    ),
                    IconButton.filled(
                      tooltip: 'Choisir une photo',
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_camera_rounded),
                    ),
                  ],
                ),
              ),
              if (_photoPath != null)
                TextButton.icon(
                  onPressed: () => setState(() => _photoPath = null),
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Retirer la photo'),
                ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nom complet',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nom requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Telephone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Telephone requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_rounded),
                title: const Text('Date d inscription'),
                subtitle: Text(AppFormatters.date(_createdAt)),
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _createdAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _createdAt = picked);
    }
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 72,
      maxWidth: 1024,
    );
    if (picked == null) {
      return;
    }

    final directory = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${directory.path}/member_photos');
    if (!photosDir.existsSync()) {
      photosDir.createSync(recursive: true);
    }

    final extension = picked.path.split('.').last;
    final fileName =
        'member_${DateTime.now().microsecondsSinceEpoch}.$extension';
    final saved = await File(picked.path).copy('${photosDir.path}/$fileName');
    setState(() => _photoPath = saved.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    try {
      final controller = ref.read(appDataControllerProvider);
      if (_isEditing) {
        await controller.updateMember(
          widget.member!.copyWith(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            createdAt: _createdAt,
            photoPath: _photoPath,
            clearPhoto: _photoPath == null,
          ),
        );
      } else {
        await controller.addMember(
          name: _nameController.text,
          phone: _phoneController.text,
          createdAt: _createdAt,
          photoPath: _photoPath,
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
