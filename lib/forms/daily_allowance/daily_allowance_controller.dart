import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../api_helper/api.dart';

String formatDaPaise(int paise) => (paise / 100).toStringAsFixed(2);

class DaRates {
  final String category;
  final int basePaise;
  final int dayPaise;
  final int nightPaise;

  DaRates({
    required this.category,
    required double baseAmount,
    required double dayAmount,
    required double nightAmount,
  }) : basePaise = (baseAmount * 100).round(),
        dayPaise = (dayAmount * 100).round(),
        nightPaise = (nightAmount * 100).round();

  int _selectedAmount(int rate, bool selected, bool meal) {
    if (!selected) return 0;
    // Half DA, rounded to the nearest paise.
    return meal ? (rate / 2).round() : rate;
  }

  Map<String, dynamic> dateEntry({
    required String date,
    required bool day,
    required bool night,
    required bool meal,
  }) {
    final dayAmount = _selectedAmount(dayPaise, day, meal);
    final nightAmount = _selectedAmount(nightPaise, night, meal);

    return {
      'date': date,
      'value': day || night ? 1 : 0,
      'day': day,
      'night': night,
      'meal': meal,
      'meal_value': meal ? 1 : 0,
      'base_amount': formatDaPaise(basePaise),
      'day_amount': formatDaPaise(dayAmount),
      'night_amount': formatDaPaise(nightAmount),
      'amount': formatDaPaise(dayAmount + nightAmount),
    };
  }

  int dateTotal({required bool day, required bool night, required bool meal}) =>
      _selectedAmount(dayPaise, day, meal) +
          _selectedAmount(nightPaise, night, meal);
}

class DailyAllowanceController {
  final TextEditingController tourIdController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController noOfDaysController = TextEditingController();
  final TextEditingController noOfNightController = TextEditingController();
  final TextEditingController daController = TextEditingController();
  final TextEditingController placeVisitController = TextEditingController();
  final TextEditingController purposeVisitController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  String? selectedTourId;
  String? selectedState;
  String? selectedDistrict;
  String? selectedBlock;
  String? selectedTourType;
  String? selectedTourTypeValue;
  String? selectedMeals;
  String? selectedMealsValue;

  List<String> tourIds = [];
  RxBool isTourLoading = false.obs;
  List<String> statesList = [];
  bool isStateLoading = false;
  List<String> districts = [];
  bool isDistrictLoading = false;
  List<String> blocksList = [];
  bool isBlockLoading = false;
  RxBool datesAutoFilled = false.obs;

  int daRate = 0;
  double stateDaRate = 0;
  DaRates? employeeRates;
  DaRates? stateRates;
  bool isStateDaLoading = false;
  int _stateRequest = 0;

  DaRates? get activeRates =>
      selectedTourId == null ? null :
      selectedTourId == 'NA' ? stateRates : employeeRates;

  String get category => activeRates?.category ?? 'NA';

  Future<void> loadTourIds(int empId) async {
    try {
      isTourLoading.value = true;
      final tours = await ApiHelper.getDailyAllowance(empId);
      tourIds = tours.map((e) => e.tourId).toSet().toList();
    } catch (_) {
      tourIds = [];
    } finally {
      isTourLoading.value = false;
    }
  }

  Future<void> loadStates() async {
    try {
      isStateLoading = true;
      final response = await ApiHelper().getStates();
      statesList = response != null && response.status == 1 ? response.data : [];
    } catch (_) {
      statesList = [];
    } finally {
      isStateLoading = false;
    }
  }

  Future<void> loadDistricts(String state) async {
    try {
      isDistrictLoading = true;
      final response = await ApiHelper().getCity(state);
      if (selectedState == state) {
        districts = response != null && response.status == 1 ? response.data : [];
      }
    } catch (_) {
      if (selectedState == state) districts = [];
    } finally {
      if (selectedState == state) isDistrictLoading = false;
    }
  }

  Future<void> loadBlocks(String district) async {
    try {
      isBlockLoading = true;
      final response = await ApiHelper().getBlock(district);
      blocksList = response != null && response.status == 1 ? response.data : [];
    } catch (_) {
      blocksList = [];
    } finally {
      isBlockLoading = false;
    }
  }

  DateTime? parseDate(String input) {
    try {
      final parts = input.trim().split(RegExp(r'[-/]'));
      if (parts.length != 3) return null;
      final ymd = input.contains('-');
      final year = int.parse(parts[ymd ? 0 : 2]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[ymd ? 2 : 0]);
      final result = DateTime(year, month, day);
      return result.year == year && result.month == month && result.day == day
          ? result : null;
    } catch (_) {
      return null;
    }
  }

  void calculateNumberOfDays() {
    final start = parseDate(fromDateController.text);
    final end = parseDate(toDateController.text);
    noOfDaysController.text = start == null || end == null || end.isBefore(start)
        ? ''
        : (DateTime.utc(end.year, end.month, end.day)
        .difference(DateTime.utc(start.year, start.month, start.day))
        .inDays + 1).toString();
    calculateDA();
  }

  Future<void> loadEmployeeDa(int empId) async {
    employeeRates = null;
    try {
      final data = await ApiHelper().getEmpDa(empId.toString());
      if (data == null) return;
      final rate = double.tryParse(data.empDa.toString());
      if (rate == null || !rate.isFinite || rate < 0) return;
      daRate = rate.round();
      // Existing employee endpoint only exposes empDa in supplied code.
      // Replace these fallback values when the employee/tour API exposes
      // category, base_amount, day_amount and night_amount.
      employeeRates = DaRates(
        category: 'NA',
        baseAmount: rate * 2,
        dayAmount: rate,
        nightAmount: rate,
      );
    } catch (e) {
      debugPrint('Employee DA load failed: $e');
    }
  }

  void resetStateDa() {
    _stateRequest++;
    stateRates = null;
    stateDaRate = 0;
    isStateDaLoading = false;
  }

  Future<void> loadStateDa(int empId, String state, String city) async {
    resetStateDa();
    final request = _stateRequest;
    isStateDaLoading = true;
    try {
      final data = await ApiHelper().getStateDa(empId.toString(), state, city);
      if (request != _stateRequest || data == null) return;
      stateDaRate = data.daAmount;
      stateRates = DaRates(
        category: data.category,
        baseAmount: data.baseAmount,
        dayAmount: data.dayAmount,
        nightAmount: data.nightAmount,
      );
    } catch (e) {
      debugPrint('State DA load failed: $e');
    } finally {
      if (request == _stateRequest) isStateDaLoading = false;
    }
  }

  void calculateDA() {
    // Legacy aggregate calculation; the form uses dateEntry/dateTotal
    // as its source of truth for individual checkboxes and meals.
    final rates = activeRates;
    if (rates == null) {
      daController.text = '0.00';
      return;
    }
    final days = int.tryParse(noOfDaysController.text) ?? 0;
    final nights = int.tryParse(noOfNightController.text) ?? 0;
    final day = rates.dateTotal(day: true, night: false, meal: selectedMealsValue == '1');
    final night = rates.dateTotal(day: false, night: true, meal: selectedMealsValue == '1');
    daController.text = formatDaPaise(days * day + nights * night);
  }

  final ImagePicker picker = ImagePicker();
  List<XFile> selectedImages = [];

  Future<void> pickFromCamera(StateSetter setState) async {
    final img = await picker.pickImage(source: ImageSource.camera);
    if (img != null) setState(() => selectedImages.add(img));
  }

  Future<void> pickFromGallery(StateSetter setState) async {
    final imgs = await picker.pickMultiImage();
    if (imgs.isNotEmpty) setState(() => selectedImages.addAll(imgs));
  }

  void dispose() {
    resetStateDa();
    tourIdController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    noOfDaysController.dispose();
    noOfNightController.dispose();
    daController.dispose();
    placeVisitController.dispose();
    purposeVisitController.dispose();
    remarksController.dispose();
  }
}
