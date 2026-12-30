class TourSundayModel {
  final int status;
  final String message;
  final List<String> dates;

  TourSundayModel({
    required this.status,
    required this.message,
    required this.dates,
  });

  factory TourSundayModel.fromJson(Map<String, dynamic> json) {
    List<String> dateList = [];

    if (json['data'] != null) {
      dateList = List<String>.from(json['data'].map((e) => e.toString()));
    }

    return TourSundayModel(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      dates: dateList,
    );
  }
}