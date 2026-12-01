import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:emp_manage_system/features/company/presentation/providers/company_provider.dart';

class CreateCompanyDialog extends ConsumerStatefulWidget {
  const CreateCompanyDialog({super.key});

  @override
  ConsumerState<CreateCompanyDialog> createState() =>
      _CreateCompanyDialogState();
}

class _CreateCompanyDialogState extends ConsumerState<CreateCompanyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onSlugChanged() {
    if (_slugController.selection.baseOffset == -1) return;
    final text = _slugController.text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]'), '-');
    if (_slugController.text != text) {
      _slugController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final service = ref.read(companyServiceProvider);
      final company = await service.createCompany(
        name: _nameController.text.trim(),
        slug: _slugController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      );

      await ref.read(selectedCompanyProvider.notifier).selectCompany(company);

      if (mounted) {
        Navigator.of(context).pop(true);
        Fluttertoast.showToast(
            msg: 'Company "${company.name}" created successfully');
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = 'Failed to create company';
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('slug')) {
          errorMsg = 'Company slug already exists. Try a different one.';
        }
        Fluttertoast.showToast(msg: errorMsg);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Company'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Company Name',
                  hintText: 'e.g. Acme Corporation',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Company name is required';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
                onChanged: (_) {
                  if (_slugController.text.isEmpty) {
                    final slug = _nameController.text
                        .toLowerCase()
                        .replaceAll(RegExp(r'[^a-z0-9]'), '-')
                        .replaceAll(RegExp(r'-+'), '-')
                        .replaceAll(RegExp(r'^-|-$'), '');
                    _slugController.text = slug;
                  }
                },
                autofocus: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _slugController,
                decoration: const InputDecoration(
                  labelText: 'Company Slug',
                  hintText: 'e.g. acme-corp',
                  border: OutlineInputBorder(),
                  prefixText: '@',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Slug is required';
                  }
                  if (!RegExp(r'^[a-z0-9-]+$').hasMatch(value)) {
                    return 'Only lowercase letters, numbers, and hyphens';
                  }
                  if (value.length < 3) {
                    return 'Slug must be at least 3 characters';
                  }
                  return null;
                },
                onChanged: (_) => _onSlugChanged(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Brief description of your company',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }
}
