import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/components/color_const.dart';
import 'package:online17000ft_new/components/custom_textform_field.dart';
import 'package:online17000ft_new/forms/travel_requisition_form/trf_controller.dart';
import '../../api_helper/api.dart';
import '../../components/custom_appbar.dart';
import '../../components/custom_date_picker.dart';
import '../../components/custom_header_section.dart';
import '../../components/custom_image_picker.dart';
import '../../components/custom_image_picker_tile.dart'
    show CustomImagePickerTile;
import '../../components/custom_submit_button.dart';
import '../../components/date_formatter.dart';
import '../../components/dropdown.dart';
import '../../components/snackbar.dart';
import '../../homepage/home_page.dart';
import '../../shared_preferences/shared_preferences.dart';
import '../form_section_card.dart';

class TrfForm extends StatefulWidget {
  const TrfForm({super.key});

  @override
  State<TrfForm> createState() => _TrfFormState();
}

class _TrfFormState extends State<TrfForm> {
  final TrfController controller = TrfController();
  Map<String, dynamic>? userData;
  int? empId;

  Future<void> loadUserData() async {
    final data = await UserSession.getUserData();
    userData = data;
    empId = int.tryParse(userData?['emp_id'].toString() ?? "0") ?? 0;
  }

  Future<void> loadData() async {
    await controller.loadModeTransport();
    await controller.loadReasonTransport();

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadUserData();
    loadData();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // DYNAMIC COLOR & ICON FOR PROJECT / DESCRIPTION FIELD
  Color get reasonColor {
    return controller.selectedReasonTransport == "Project"
        ? Colors.orange.shade400
        : controller.selectedReasonTransport == "Other"
        ? Colors.red.shade400
        : Colors.grey.shade400;
  }

  IconData get reasonIcon {
    return controller.selectedReasonTransport == "Project"
        ? Icons.work_rounded
        : controller.selectedReasonTransport == "Other"
        ? Icons.description_rounded
        : Icons.remove_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: CustomFormAppBar(
          title: "Travel Requisition Form",
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          centerTitle: false,
        ),

        body: Column(
          children: [
            CustomFormHeader(
              title: 'Submit Travel Requisition',
              subtitle: 'Fill in the details below',
              icon: Icons.receipt_long_rounded,
              backgroundColor: AppColors.primary,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.calendar_today_rounded,
                      color: Colors.pink.shade400,
                      label: 'Date',
                      child: CustomDatePicker(
                        controller: controller.dateController,
                        hintText: "Select Date",
                        accentColor: Colors.pink.shade400,
                        onDateSelected: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(height: 16),

                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.business_rounded,
                      color: Colors.blue.shade400,
                      label: 'From',
                      child: CustomTextFormField(
                        hintText: 'Source From',
                        textController: controller.fromController,
                        accentColor: Colors.blue.shade400,
                      ),
                    ),
                    const SizedBox(height: 16),

                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.business_rounded,
                      color: Colors.blue.shade400,
                      label: 'To',
                      child: CustomTextFormField(
                        hintText: 'Source To',
                        textController: controller.toController,
                        accentColor: Colors.blue.shade400,
                      ),
                    ),

                    const SizedBox(height: 16),

                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.account_balance_wallet_rounded,
                      color: Colors.teal.shade400,
                      label: 'Mode of Transport',
                      child: CustomDropdown(
                        value: controller.selectedModeTransport,
                        hintText: 'Select Transport Mode',
                        items: controller.modeTransportList,
                        accentColor: Colors.teal.shade400,
                        onChanged: (String? newValue) {
                          setState(() {
                            controller.selectedModeTransport = newValue;
                          });
                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --------------------------
                    // REASON FOR TRAVEL
                    // --------------------------
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.store_rounded,
                      color: Colors.teal.shade400,
                      label: 'Reason for Travel',
                      child: CustomDropdown(
                        value: controller.selectedReasonTransport,
                        hintText: 'Select Reason',
                        items: controller.reasonTransportList,
                        accentColor: Colors.teal.shade400,
                        onChanged: (String? newValue) {
                          setState(() {
                            controller.selectedReasonTransport = newValue;

                            // CLEAR FIELDS ON CHANGE
                            controller.projectNameController.clear();
                            controller.travelReasonDescControllerController
                                .clear();
                          });

                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ================================
                    // SHOW PROJECT NAME OR DESCRIPTION
                    // ================================

                    // SHOW PROJECT NAME ONLY IF "PROJECT" SELECTED
                    if (controller.selectedReasonTransport == "Project")
                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.work_rounded,
                        color: Colors.orange.shade400,
                        label: 'Name of Project',
                        child: CustomTextFormField(
                          hintText: 'Enter Project Name',
                          textController: controller.projectNameController,
                          accentColor: Colors.orange.shade400,
                        ),
                      ),

                    // SHOW DESCRIPTION ONLY IF NOT PROJECT
                    if (controller.selectedReasonTransport != "Project")
                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.description_rounded,
                        color: Colors.red.shade400,
                        label: 'Description',
                        child: CustomTextFormField(
                          hintText: 'Enter Description',
                          textController:
                              controller.travelReasonDescControllerController,
                          accentColor: Colors.red.shade400,
                          maxlines: 2,
                        ),
                      ),

                    const SizedBox(height: 16),

                    // remarks
                    FormSectionCard(
                      icon: Icons.description_rounded,
                      color: Colors.indigo.shade400,
                      label: 'Remarks',
                      child: CustomTextFormField(
                        hintText: 'Enter Remarks...',
                        textController: controller.remarkController,
                        maxlines: 2,
                        accentColor: Colors.indigo.shade400,
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: Obx(
                        () => SubmitButton(
                          isLoading: controller.isLoading.value,
                          title: "Submit Travel Form",
                          color: AppColors.primary,
                          onPressed: () async {
                            String? validateExpenseForm(TrfController c) {
                              // -------- BASIC FIELDS ----------
                              if (c.dateController.text.isEmpty) {
                                return "Date is required";
                              }

                              if (c.fromController.text.isEmpty) {
                                return "From Source is required";
                              }

                              if (c.toController.text.isEmpty) {
                                return "To Source is required";
                              }

                              if (c.selectedModeTransport == null) {
                                return "Please select Mode of Transport";
                              }

                              if (c.selectedReasonTransport == null) {
                                return "Please select Reason for Travel";
                              }

                              // PROJECT → Project Name Required
                              if (c.selectedReasonTransport == "Project" &&
                                  c.projectNameController.text.isEmpty) {
                                return "Project Name is required";
                              }

                              // OTHER → Description Required
                              if (c.selectedReasonTransport != "Project" &&
                                  c
                                      .travelReasonDescControllerController
                                      .text
                                      .isEmpty) {
                                return "Description is required";
                              }

                              return null; // All Good
                            }

                            String? error = validateExpenseForm(controller);

                            if (error != null) {
                              customSnackbarPremium("Error", error, "error");
                              return;
                            }
                            controller.isLoading.value = true;
                            var result = await ApiHelper().insertTrf(
                              travelDate: DateFormatterHelper.formatToYMD(
                                controller.dateController.text,
                              ),
                              travelFrom: controller.fromController.text,
                              travelTo: controller.toController.text,
                              modeOfTransport:
                                  controller.selectedModeTransport!,
                              reason: controller.selectedReasonTransport!,
                              projectName:
                                  controller.projectNameController.text,
                              description:
                                  controller
                                      .travelReasonDescControllerController
                                      .text,
                              remark: controller.remarkController.text,

                              uid: empId.toString(),
                            );

                            print(result);
                            controller.isLoading.value = false;

                            if (result != null && result["status"] == 1) {
                              // SUCCESS SNACKBAR
                              customSnackbarPremium(
                                "Success",
                                result["message"] ?? "Success",
                                "success",
                              );

                              // Clear form after success (optional)
                              controller.clearForm();
                              Get.offAll(() => HomePage());
                            } else {
                              // FAILURE SNACKBAR
                              customSnackbarPremium(
                                "Failed",
                                result?["message"] ?? "Something went wrong!",
                                "error",
                              );
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
