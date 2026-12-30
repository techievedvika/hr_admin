import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:online17000ft_new/api_helper/api.dart';

class LeaveControllerForm extends GetxController {
// CL SL EL Section
  var cl = 0.0.obs;
  var sl = 0.0.obs;
  var el = 0.0.obs;
  var isLoading = false.obs;

  Future<void> fetchLeaveData(String empId) async {
    try {
      isLoading.value = true;

      final leaveData = await ApiHelper().fetchRemainingLeaves(empId);

      cl.value = (leaveData['CL'] ?? 0).toDouble();
      sl.value = (leaveData['SL'] ?? 0).toDouble();
      el.value = (leaveData['EL'] ?? 0).toDouble();

    } catch (e) {
      print("Error fetching leave data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  List<String> coDates = [];
  String selectedLieuDate = '';

  void loadSundayDates(String empId) async {
    var data = await ApiHelper.fetchTourSundays(empId);
    if (data != null) {
      coDates = data.dates;
    } else {
      coDates = [];
    }
  }



  // Controllers
  final TextEditingController leaveTypeController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController numberOfLeaveController = TextEditingController();
  final TextEditingController medicalPhotoController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  final TextEditingController lieuDateController = TextEditingController();
  final ImagePicker picker = ImagePicker();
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

  // Dates
  DateTime? startDate;
  DateTime? endDate;

  // ------------------ DATE FORMATTER ------------------
  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  // ------------------ DATE SETTER ------------------
  void setDates(DateTime selectedStartDate, DateTime selectedEndDate) {
    startDate = DateTime(
      selectedStartDate.year,
      selectedStartDate.month,
      selectedStartDate.day,
    );

    endDate = DateTime(
      selectedEndDate.year,
      selectedEndDate.month,
      selectedEndDate.day,
    );

    // Update text fields in d/m/Y format
    startDateController.text = formatDate(startDate!);
    endDateController.text = formatDate(endDate!);

    update();
  }

  // Validation
  String? startDateFieldError;
  String? endDateFieldError;
  bool? lieuFieldError;

  void validateStartDate() {
    if (startDate == null) {
      startDateFieldError = 'Please select a start date.';
    } else {
      startDateFieldError = null;
    }
  }

  void validateEndDate() {
    if (endDate == null) {
      endDateFieldError = 'Please select an end date.';
    } else if (numberOfLeaveController.text == '0.5' &&
        endDate!.difference(startDate!).inDays > 0) {
      endDateFieldError =
          'For half-day leave, end date must be the same as start date.';
    } else {
      endDateFieldError = null;
    }
  }

  updateTotalDays() {
    if (selectedHalfDay == 'Yes') {
      numberOfLeaveController.text = '0.5';
      if (startDate != null) endDate = startDate;
    } else if (startDate != null && endDate != null) {
      final totalDays = endDate!.difference(startDate!).inDays + 1;
      numberOfLeaveController.text = totalDays.toString();
    } else {
      numberOfLeaveController.clear();
    }
  }

  // Dropdowns
  String? selectedLeaveType;
  String? selectedHalfDay;

  // Clear all fields
  void clearFields() {
    leaveTypeController.clear();
    numberOfLeaveController.clear();
    startDateController.clear();
    endDateController.clear();
    medicalPhotoController.clear();
    messageController.clear();
    lieuDateController.clear();

    selectedLeaveType = null;
    selectedHalfDay = null;

    startDate = null;
    endDate = null;
    isLoading.value = false;


    startDateFieldError = null;
    endDateFieldError = null;

    update();
  }
}
