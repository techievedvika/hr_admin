class StateDaModal {
  final String state;
  final String city;
  final String category;
  final double baseAmount;
  final double daAmount;
  final double dayAmount;
  final double nightAmount;

  const StateDaModal({
    required this.state,
    required this.city,
    required this.category,
    required this.baseAmount,
    required this.daAmount,
    required this.dayAmount,
    required this.nightAmount,
  });

  factory StateDaModal.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map) {
      throw const FormatException('Invalid DA response data');
    }

    double readAmount(String key) {
      final value = double.tryParse(data[key].toString());
      if (value == null || !value.isFinite || value < 0) {
        throw FormatException('Invalid DA amount: $key');
      }
      return value;
    }

    final category = data['category']?.toString().trim() ?? '';
    if (category.isEmpty) {
      throw const FormatException('Missing DA category');
    }

    return StateDaModal(
      state: data['state']?.toString() ?? '',
      city: data['city']?.toString() ?? '',
      category: category,
      baseAmount: readAmount('base_amount'),
      daAmount: readAmount('da_amount'),
      dayAmount: readAmount('day_amount'),
      nightAmount: readAmount('night_amount'),
    );
  }
}
