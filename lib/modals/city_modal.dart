class CityModal {
  final int status;
  final String message;
  final List<String> data;

  CityModal({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CityModal.fromJson(Map<String, dynamic> json) {
    return CityModal(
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
