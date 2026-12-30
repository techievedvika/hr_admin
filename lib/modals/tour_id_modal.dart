class NonBudgetedTour {
  final String tourId;
  final String dateFrom;
  final String dateTo;
  final String officeName;
  final String createdBy;
  final String expiryDate;
  final String itemName;

  NonBudgetedTour({
    required this.tourId,
    required this.dateFrom,
    required this.dateTo,
    required this.officeName,
    required this.createdBy,
    required this.expiryDate,
    required this.itemName,
  });

  factory NonBudgetedTour.fromJson(Map<String, dynamic> json) {
    return NonBudgetedTour(
      tourId: json['tour_id'] ?? '',
      dateFrom: json['datefrom'] ?? '',
      dateTo: json['dateto'] ?? '',
      officeName: json['office_name'] ?? '',
      createdBy: json['created_by'] ?? '',
      expiryDate: json['expiry_date'] ?? '',
      itemName: json['itemName'] ?? '',
    );
  }
}
