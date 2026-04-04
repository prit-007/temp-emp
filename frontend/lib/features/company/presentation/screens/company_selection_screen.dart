import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:emp_manage_system/features/company/data/models/company.dart';
import 'package:emp_manage_system/features/company/presentation/providers/company_provider.dart';
import 'package:emp_manage_system/features/company/presentation/screens/company_create_dialog.dart';

class CompanySelectionScreen extends ConsumerStatefulWidget {
  const CompanySelectionScreen({super.key});

  @override
  ConsumerState<CompanySelectionScreen> createState() =>
      _CompanySelectionScreenState();
}

class _CompanySelectionScreenState
    extends ConsumerState<CompanySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Company> _filteredCompanies = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCompanies(List<Company> companies) {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCompanies = companies.where((c) {
        return c.name.toLowerCase().contains(query) ||
            c.slug.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _selectCompany(Company company) async {
    try {
      final service = ref.read(companyServiceProvider);
      await service.selectCompany(company.id);
      await ref.read(selectedCompanyProvider.notifier).selectCompany(company);

      if (mounted) {
        Navigator.of(context).pop();
        Fluttertoast.showToast(msg: 'Switched to ${company.name}');
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(msg: 'Failed to switch company: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final companiesAsync = ref.watch(myCompaniesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Company'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            onPressed: () => _showCreateCompanyDialog(),
            tooltip: 'Create new company',
          ),
        ],
      ),
      body: companiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(myCompaniesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (companies) {
          if (_filteredCompanies.isEmpty && _searchController.text.isEmpty) {
            _filteredCompanies = companies;
          }

          if (companies.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.business_center_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'No companies found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Create a new company to get started'),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showCreateCompanyDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Create Company'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search companies...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                  onChanged: (_) => _filterCompanies(companies),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredCompanies.length,
                  itemBuilder: (context, index) {
                    final company = _filteredCompanies[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            company.initials,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          company.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('@${company.slug}'),
                            if (company.memberRole != null)
                              Text(
                                'Role: ${company.memberRole}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _selectCompany(company),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCreateCompanyDialog() {
    showDialog(
      context: context,
      builder: (context) => const CreateCompanyDialog(),
    ).then((result) {
      if (result == true) {
        ref.invalidate(myCompaniesProvider);
      }
    });
  }
}
