import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../api_helper/api.dart';

class ExpenseClaimController {
  // -------------------- TEXT CONTROLLERS --------------------

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  // -------------------- DROPDOWNS --------------------

  String? selectedExpenseHead;
  var isLoading = false.obs;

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

  // -------------------- IMAGE PICKER --------------------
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

  Future<void> pickPdf(StateSetter setState) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );

    if (result != null) {
      setState(() {
        selectedImages.addAll(
          result.files
              .where((file) => file.path != null)
              .map((file) => XFile(file.path!))
              .toList(),
        );
      });
    }
  }

  // -------------------- CLEANUP --------------------
  void dispose() {
    descriptionController.dispose();
    dateController.dispose();
  }

  void clearForm() {
    // ---- Clear text fields ----
    descriptionController.clear();
    dateController.clear();

    // ---- Reset dropdown selections ----

    selectedExpenseHead = null;
    isLoading.value = false;

    // ---- Clear selected images ----
    selectedImages.clear();
  }
}
