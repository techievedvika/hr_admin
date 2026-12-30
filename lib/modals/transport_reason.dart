class TransportReasonModal {
  final int id;
  final String reason;

  TransportReasonModal({required this.id, required this.reason});

  factory TransportReasonModal.fromJson(Map<String, dynamic> json) {
    return TransportReasonModal(
      id: json['id'] ?? 0,
      reason: json['reason'] ?? '',
    );
  }
}
