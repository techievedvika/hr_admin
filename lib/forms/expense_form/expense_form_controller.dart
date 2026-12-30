import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../api_helper/api.dart';
import '../../modals/staff_modal.dart';

class ExpenseFormController {
  // -------------------- TEXT CONTROLLERS --------------------
  final TextEditingController centerController = TextEditingController();
  final TextEditingController tourIdController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController invoiceNoController = TextEditingController();
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController invoiceAmountController = TextEditingController();
  final TextEditingController paymentDateController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();
  final TextEditingController chequeNoController = TextEditingController();
  final TextEditingController referenceNoController = TextEditingController();

  // -------------------- DROPDOWNS --------------------
  String? selectedVendorName;
  String? selectedTourId;
  String? selectedExpenseHead;
  String? selectedBudgetHead;
  String? selectedProgrammeName;
  String? selectedExpenseBy;
  String? selectedPaymentType;
  String? selectedPaidBy;
  String? selectedModeOfPayment;

  List<String> vendorNames = [];
  bool isVendorLoading = false;
  var isLoading = false.obs;

  Future<void> loadVendors() async {
    try {
      isVendorLoading = true;

      final vendors = await ApiHelper.getVendors();

      vendorNames =
          vendors
              .map((v) => v.vendorName.trim())
              .where((name) => name.isNotEmpty)
              .toList();
    } catch (e) {
      vendorNames = [];
    } finally {
      isVendorLoading = false;
    }
  }

  List<String> tourIds = []; // dynamic from API
  RxBool isTourLoading = false.obs;

  Future<void> loadTourIds(int empId) async {
    try {
      isTourLoading.value = true;

      final tours = await ApiHelper.getNonBudgetedTours(empId);

      tourIds = tours.map((e) => e.tourId).toList();
    } catch (e) {
      tourIds = [];
    } finally {
      isTourLoading.value = false;
    }
  }

  List<String> expenseHeadList = [];
  bool isExpenseHeadLoading = false;

  Future<void> loadExpenseHeads() async {
    try {
      isExpenseHeadLoading = true;

      final heads = await ApiHelper.getExpenseHeads();

      expenseHeadList =
          heads
              .map((e) => e.name.trim())
              .where((name) => name.isNotEmpty)
              .toList();
    } catch (e) {
      expenseHeadList = [];
    } finally {
      isExpenseHeadLoading = false;
    }
  }

  List<EmployeeModel> employeeList = [];
  List<String> employeeNameList = [];
  bool isEmployeeLoading = false;

  int? selectedExpenseById;
  int? selectedPaidById;

  Future<void> loadEmployees() async {
    try {
      isEmployeeLoading = true;

      employeeList = await ApiHelper.getEmployees();

      employeeNameList =
          employeeList
              .map((e) => "${e.firstName} ${e.lastName}".trim())
              .toList();
    } catch (e) {
      employeeList = [];
      employeeNameList = [];
    } finally {
      isEmployeeLoading = false;
    }
  }

  List<String> programNameList = [];
  bool isProgramLoading = false;

  Future<void> loadPrograms() async {
    try {
      isProgramLoading = true;

      final programs = await ApiHelper.getPrograms();

      programNameList =
          programs
              .where((p) => p.status.toLowerCase() == "active")
              .map((p) => p.program.trim())
              .where((name) => name.isNotEmpty)
              .toList();
    } catch (e) {
      programNameList = [];
    } finally {
      isProgramLoading = false;
    }
  }

  List<String> paymentTypeList = [];
  bool isPaymentTypeLoading = false;

  Future<void> loadPaymentType() async {
    try {
      isPaymentTypeLoading = true;

      final paymentTypes = await ApiHelper.getPaymentType();

      paymentTypeList =
          paymentTypes
              .map((p) => p.pName.trim())
              .where((name) => name.isNotEmpty)
              .toList();
    } catch (e) {
      paymentTypeList = [];
    } finally {
      isPaymentTypeLoading = false;
    }
  }

  List<String> paymentModeList = [];
  bool isPaymentModeLoading = false;

  Future<void> loadPaymentMode() async {
    try {
      isPaymentModeLoading = true;

      final paymentModes = await ApiHelper.getPaymentMode();

      paymentModeList =
          paymentModes
              .map((p) => p.name.trim())
              .where((name) => name.isNotEmpty)
              .toList();
    } catch (e) {
      paymentModeList = [];
    } finally {
      isPaymentModeLoading = false;
    }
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
    centerController.dispose();
    tourIdController.dispose();
    amountController.dispose();
    descriptionController.dispose();
    dateController.dispose();
    invoiceNoController.dispose();
    invoiceDateController.dispose();
    invoiceAmountController.dispose();
    paymentDateController.dispose();
    paidAmountController.dispose();
  }

  void clearForm() {
    // ---- Clear text fields ----
    centerController.clear();
    tourIdController.clear();
    amountController.clear();
    descriptionController.clear();
    dateController.clear();
    invoiceNoController.clear();
    invoiceDateController.clear();
    invoiceAmountController.clear();
    paymentDateController.clear();
    paidAmountController.clear();
    chequeNoController.clear();
    referenceNoController.clear();

    // ---- Reset dropdown selections ----
    selectedVendorName = null;
    selectedTourId = null;
    selectedExpenseHead = null;
    selectedBudgetHead = null;
    selectedProgrammeName = null;
    selectedExpenseBy = null;
    selectedPaymentType = null;
    selectedPaidBy = null;
    selectedModeOfPayment = null;

    // ---- Clear employee ID selections ----
    selectedExpenseById = null;
    selectedPaidById = null;

    // ---- Clear selected images ----
    selectedImages.clear();

    // ---- Reset loaders ----
    isLoading.value = false;

    // ---- (OPTIONAL) force UI refresh if using GetBuilder ----
    // update();
  }
}
