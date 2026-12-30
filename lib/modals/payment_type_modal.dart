class PaymentTypeModal {
  final int pId;
  final String pName;

  PaymentTypeModal({
    required this.pId,
    required this.pName,
  });

  factory PaymentTypeModal.fromJson(Map<String, dynamic> json) {
    return PaymentTypeModal(
      pId: json['p_id'] ?? 0,
      pName: json['p_name'] ?? '',
    );
  }
}
