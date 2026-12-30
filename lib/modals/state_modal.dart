class StateModal {
  final int status;
  final String message;
  final List<String> data;

  StateModal({required this.status, required this.message, required this.data});

  factory StateModal.fromJson(Map<String, dynamic> json) {
    return StateModal(
      status: json['status'],
      message: json['message'],
      data: List<String>.from(json['data'].map((x) => x)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "message": message,
      "data": List<dynamic>.from(data.map((x) => x)),
    };
  }
}
