class PaymentModeModal {
  final int id;
  final String name;

  PaymentModeModal({
    required this.id,
    required this.name,
  });

  factory PaymentModeModal.fromJson(Map<String, dynamic> json) {
    return PaymentModeModal(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}
