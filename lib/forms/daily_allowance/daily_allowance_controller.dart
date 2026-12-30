import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../api_helper/api.dart';
import '../../modals/staff_modal.dart';

class DailyAllowanceController {
  // -------------------- TEXT CONTROLLERS --------------------
  final TextEditingController tourIdController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController noOfDaysController = TextEditingController();
  final TextEditingController noOfNightController = TextEditingController();
  final TextEditingController daController = TextEditingController();
  final TextEditingController placeVisitController = TextEditingController();
  final TextEditingController purposeVisitController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  // -------------------- DROPDOWNS --------------------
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
  // State list
  List<String> statesList = [];
  bool isStateLoading = false;

  List<String> districts = [];
  bool isDistrictLoading = false;

  List<String> blocksList = [];
  bool isBlockLoading = false;
  int daRate = 0;
  int stateDaRate = 0;
  RxBool datesAutoFilled = false.obs; // NEW FLAG

  Future<void> loadTourIds(int empId) async {
    try {
      isTourLoading.value = true;

      final tours = await ApiHelper.getDailyAllowance(empId);
      print(tours);

      tourIds = tours.map((e) => e.tourId).toList();
    } catch (e) {
      tourIds = [];
    } finally {
      isTourLoading.value = false;
    }
  }

  // ------------------- LOAD STATES -------------------
  Future<void> loadStates() async {
    try {
      isStateLoading = true;

      final response = await ApiHelper().getStates();

      if (response != null && response.status == 1) {
        statesList = response.data; // list of strings
      } else {
        statesList = [];
      }
    } catch (e) {
      statesList = [];
    } finally {
      isStateLoading = false;
    }
  }

  Future<void> loadDistricts(String state) async {
    try {
      isDistrictLoading = true;

      final response = await ApiHelper().getCity(state);
      print("Selected State: $state");
      print("District API Response: ${response?.data}");

      if (response != null && response.status == 1) {
        districts = response.data; // list of strings
      } else {
        districts = [];
      }
    } catch (e) {
      districts = [];
    } finally {
      isDistrictLoading = false;
    }
  }

  Future<void> loadBlocks(String district) async {
    try {
      isBlockLoading = true;

      final response = await ApiHelper().getBlock(district);

      if (response != null && response.status == 1) {
        blocksList = response.data; // list of strings
      } else {
        blocksList = [];
      }
    } catch (e) {
      blocksList = [];
    } finally {
      isBlockLoading = false;
    }
  }

  DateTime? parseDate(String input) {
    try {
      // If format is YYYY-MM-DD
      if (input.contains('-')) {
        final parts = input.split('-');
        int year = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int day = int.parse(parts[2]);
        return DateTime(year, month, day);
      }

      // If format is DD/MM/YYYY
      if (input.contains('/')) {
        final parts = input.split('/');
        int day = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  void calculateNumberOfDays() {
    if (fromDateController.text.isNotEmpty &&
        toDateController.text.isNotEmpty) {
      final start = parseDate(fromDateController.text);
      final end = parseDate(toDateController.text);

      if (start == null || end == null) {
        noOfDaysController.text = "";
        calculateDA();
        return;
      }

      int days = end.difference(start).inDays + 1;

      if (days < 1) {
        noOfDaysController.text = "";
        calculateDA();
        return;
      }

      noOfDaysController.text = days.toString();
      calculateDA(); // 🔥 auto update DA
    }
  }

  Future<void> loadEmployeeDa(int empId) async {
    final daData = await ApiHelper().getEmpDa(empId.toString());

    if (daData != null) {
      daRate = daData.empDa;
    }
  }

  Future<void> loadStateDa(int empId, String state, String city) async {
    final daData = await ApiHelper().getStateDa(empId.toString(), state, city);

    if (daData != null) {
      stateDaRate = daData.daAmount;
    }
  }

  void calculateDA() {
    int days = int.tryParse(noOfDaysController.text) ?? 0;
    int nights = int.tryParse(noOfNightController.text) ?? 0;

    int rate = selectedTourId == "NA" ? stateDaRate : daRate;

    int totalDA = (days + nights) * rate;

    // 🔥 If Meals = Yes (1) → Half DA
    if (selectedMealsValue == "1") {
      totalDA = (totalDA / 2).round();
    }

    daController.text = totalDA.toString();
  }

  // -------------------- IMAGE PICKER --------------------
  final ImagePicker picker = ImagePicker();
  // Add this instead of single XFile
  List<XFile> selectedImages = [];

  Future<void> pickFromCamera(StateSetter setState) async {
    final img = await picker.pickImage(source: ImageSource.camera);
    if (img != null) {
      setState(() {
        selectedImages.add(img);
      });
    }
  }

  Future<void> pickFromGallery(StateSetter setState) async {
    final imgs = await picker.pickMultiImage();
    setState(() {
      selectedImages.addAll(imgs);
    });
  }

  // -------------------- CLEANUP --------------------
  void dispose() {
    tourIdController.dispose();
  }
}
