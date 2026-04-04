class PayrollLedgerEntry {
  final String id;
  final String employeeId;
  final String payrollMonth;
  final String entryType;
  final String description;
  final double amount;
  final String status;
  final String? referenceRuleId;
  final String? reversalOfId;
  final DateTime createdAt;
  final String createdBy;
  final DateTime? approvedAt;
  final String? approvedBy;

  PayrollLedgerEntry({
    required this.id,
    required this.employeeId,
    required this.payrollMonth,
    required this.entryType,
    required this.description,
    required this.amount,
    required this.status,
    this.referenceRuleId,
    this.reversalOfId,
    required this.createdAt,
    required this.createdBy,
    this.approvedAt,
    this.approvedBy,
  });

  factory PayrollLedgerEntry.fromJson(Map<String, dynamic> json) {
    return PayrollLedgerEntry(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      payrollMonth: json['payroll_month'] as String,
      entryType: json['entry_type'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      referenceRuleId: json['reference_rule_id'] as String?,
      reversalOfId: json['reversal_of_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      createdBy: json['created_by'] as String,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      approvedBy: json['approved_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'employee_id': employeeId,
        'payroll_month': payrollMonth,
        'entry_type': entryType,
        'description': description,
        'amount': amount,
        'status': status,
        if (referenceRuleId != null) 'reference_rule_id': referenceRuleId,
        if (reversalOfId != null) 'reversal_of_id': reversalOfId,
        'created_at': createdAt.toIso8601String(),
        'created_by': createdBy,
        if (approvedAt != null) 'approved_at': approvedAt!.toIso8601String(),
        if (approvedBy != null) 'approved_by': approvedBy,
      };

  bool get isCredit => entryType == 'credit';
  bool get isDeduction => entryType == 'deduction';
  bool get isReversal => entryType == 'reversal';
  bool get isApproved => status == 'approved';
  bool get isFinalized => status == 'finalized';
}
