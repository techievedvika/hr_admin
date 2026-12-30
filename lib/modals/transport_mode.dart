class TransportModeModal {
  final int id;
  final String name;

  TransportModeModal({
    required this.id,
    required this.name,
  });

  factory TransportModeModal.fromJson(Map<String, dynamic> json) {
    return TransportModeModal(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}
