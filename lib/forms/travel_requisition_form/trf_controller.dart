import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../api_helper/api.dart';

class TrfController {
  // -------------------- TEXT CONTROLLERS --------------------

  final TextEditingController dateController = TextEditingController();
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();
  final TextEditingController modeTransportController = TextEditingController();
  final TextEditingController reasonTravelController = TextEditingController();
  final TextEditingController projectNameController = TextEditingController();
  final TextEditingController travelReasonDescControllerController =
      TextEditingController();
  final TextEditingController isFundedController = TextEditingController();
  final TextEditingController funderNameController = TextEditingController();
  final TextEditingController noFundedDescriptionController =
      TextEditingController();
  final TextEditingController remarkController = TextEditingController();

  // -------------------- DROPDOWNS --------------------

  String? selectedModeTransport;
  String? selectedReasonTransport;
  var isLoading = false.obs;

  List<String> modeTransportList = [];
  bool isModeTransportLoading = false;

  Future<void> loadModeTransport() async {
    try {
      isModeTransportLoading = true;

      final heads = await ApiHelper.getTransportMode();

      modeTransportList =
          heads
              .map((e) => e.name.trim())
              .where((name) => name.isNotEmpty)
              .toList();
    } catch (e) {
      modeTransportList = [];
    } finally {
      isModeTransportLoading = false;
    }
  }

  List<String> reasonTransportList = [];
  bool isReasonTransportLoading = false;

  Future<void> loadReasonTransport() async {
    try {
      isReasonTransportLoading = true;

      final heads = await ApiHelper.getTransportReason();

      reasonTransportList =
          heads
              .map((e) => e.reason.trim())
              .where((reason) => reason.isNotEmpty)
              .toList();
    } catch (e) {
      reasonTransportList = [];
    } finally {
      isReasonTransportLoading = false;
    }
  }

  // -------------------- CLEANUP --------------------
  void dispose() {
    dateController.dispose();
  }

  void clearForm() {
    // ---- Clear text fields ----
    dateController.clear();

    // ---- Reset dropdown selections ----

    selectedModeTransport = null;
    isLoading.value = false;

    // ---- Clear selected images ----
  }
}
