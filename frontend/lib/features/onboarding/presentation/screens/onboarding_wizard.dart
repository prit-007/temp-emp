import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/company/presentation/providers/company_provider.dart';

class OnboardingWizard extends ConsumerStatefulWidget {
  final String companyId;
  const OnboardingWizard({super.key, required this.companyId});

  @override
  ConsumerState<OnboardingWizard> createState() => _OnboardingWizardState();
}

class _OnboardingWizardState extends ConsumerState<OnboardingWizard> {
  int _currentStep = 0;
  String _selectedIndustry = 'it';
  String _companySize = 'small';
  String _timezone = 'UTC';
  String _currency = 'USD';
  bool _isLoading = false;

  final _industries = const [
    {'value': 'it', 'label': 'Information Technology', 'icon': Icons.computer},
    {'value': 'manufacturing', 'label': 'Manufacturing', 'icon': Icons.factory},
    {
      'value': 'healthcare',
      'label': 'Healthcare',
      'icon': Icons.medical_services
    },
    {
      'value': 'retail',
      'label': 'Retail & E-commerce',
      'icon': Icons.shopping_cart
    },
    {
      'value': 'construction',
      'label': 'Construction',
      'icon': Icons.construction
    },
    {'value': 'education', 'label': 'Education', 'icon': Icons.school},
    {'value': 'hospitality', 'label': 'Hospitality', 'icon': Icons.hotel},
    {
      'value': 'logistics',
      'label': 'Logistics & Transport',
      'icon': Icons.local_shipping
    },
  ];

  final _sizes = const [
    {'value': 'micro', 'label': '1-15 employees', 'icon': Icons.person},
    {'value': 'small', 'label': '16-50 employees', 'icon': Icons.people},
    {'value': 'medium', 'label': '51-250 employees', 'icon': Icons.groups},
    {'value': 'large', 'label': '251-1000 employees', 'icon': Icons.apartment},
    {'value': 'enterprise', 'label': '1000+ employees', 'icon': Icons.business},
  ];

  final _currencies = const [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'AED',
    'SAR',
    'CAD',
    'AUD'
  ];
  final _timezones = const [
    'UTC',
    'America/New_York',
    'America/Chicago',
    'Europe/London',
    'Europe/Paris',
    'Asia/Dubai',
    'Asia/Kolkata',
    'Asia/Shanghai'
  ];

  Future<void> _complete() async {
    setState(() => _isLoading = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.patch(ApiEndpoints.settings, data: {
        'industry': _selectedIndustry,
        'company_size': _companySize,
        'timezone': _timezone,
        'currency': _currency,
      });

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Company setup complete!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save settings: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Setup'),
        automaticallyImplyLeading: false,
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 3) {
            setState(() => _currentStep++);
          } else {
            _complete();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : details.onStepContinue,
                  child: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_currentStep == 3 ? 'Complete' : 'Next'),
                ),
                if (_currentStep > 0)
                  TextButton(
                      onPressed: _isLoading ? null : details.onStepCancel,
                      child: const Text('Back')),
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Industry'),
            content: _buildIndustryStep(),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: const Text('Company Size'),
            content: _buildSizeStep(),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: const Text('Preferences'),
            content: _buildPreferencesStep(),
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: const Text('Review'),
            content: _buildReviewStep(),
            isActive: _currentStep >= 3,
            state: StepState.indexed,
          ),
        ],
      ),
    );
  }

  Widget _buildIndustryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
            'Select your industry to get default shifts, departments, and policies.'),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
          ),
          itemCount: _industries.length,
          itemBuilder: (context, index) {
            final industry = _industries[index];
            final isSelected = _selectedIndustry == industry['value'];
            return Card(
              color: isSelected
                  ? Theme.of(context).primaryColor.withOpacity(0.1)
                  : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: InkWell(
                onTap: () => setState(
                    () => _selectedIndustry = industry['value'] as String),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(industry['icon'] as IconData,
                          size: 32, color: Theme.of(context).primaryColor),
                      const SizedBox(height: 8),
                      Text(
                        industry['label'] as String,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSizeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('How many employees does your company have?'),
        const SizedBox(height: 16),
        ..._sizes.map((size) {
          final isSelected = _companySize == size['value'];
          return Card(
            color: isSelected
                ? Theme.of(context).primaryColor.withOpacity(0.1)
                : null,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(size['icon'] as IconData,
                  color: Theme.of(context).primaryColor),
              title: Text(size['label'] as String),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
              onTap: () =>
                  setState(() => _companySize = size['value'] as String),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPreferencesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _currency,
          decoration: const InputDecoration(
              labelText: 'Currency', border: OutlineInputBorder()),
          items: _currencies
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (v) => setState(() => _currency = v!),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _timezone,
          decoration: const InputDecoration(
              labelText: 'Timezone', border: OutlineInputBorder()),
          items: _timezones
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: (v) => setState(() => _timezone = v!),
        ),
      ],
    );
  }

  Widget _buildReviewStep() {
    final industry =
        _industries.firstWhere((i) => i['value'] == _selectedIndustry);
    final size = _sizes.firstWhere((s) => s['value'] == _companySize);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Please review your settings:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildReviewItem(
            'Industry', industry['label'] as String, Icons.category),
        _buildReviewItem('Company Size', size['label'] as String, Icons.people),
        _buildReviewItem('Currency', _currency, Icons.attach_money),
        _buildReviewItem('Timezone', _timezone, Icons.public),
        const SizedBox(height: 16),
        const Text(
          'These settings will configure default shifts, departments, and attendance policies for your company.',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildReviewItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
