class StateDaModal {
  final String state;
  final String city;
  final String category;
  final int daAmount;

  StateDaModal({
    required this.state,
    required this.city,
    required this.category,
    required this.daAmount,
  });

  factory StateDaModal.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};

    return StateDaModal(
      state: data['state'] ?? "",
      city: data['city'] ?? "",
      category: data['category'] ?? "",
      daAmount: int.tryParse(data['da_amount'].toString()) ?? 0,
    );
  }
}