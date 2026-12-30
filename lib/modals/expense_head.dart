class ExpenseHead {
  final int id;
  final String name;
  final String type;

  ExpenseHead({
    required this.id,
    required this.name,
    required this.type,
  });

  factory ExpenseHead.fromJson(Map<String, dynamic> json) {
    return ExpenseHead(
      id: json['id'] ?? 0,
      name: json['expensehead_name'] ?? '',
      type: json['expense_head_type'] ?? '',
    );
  }
}
