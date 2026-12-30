// -------------- YOUR COMPLETE UPDATED FILE STARTS HERE ---------------------

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/components/color_const.dart';
import '../../api_helper/api.dart';
import '../../components/custom_appbar.dart';
import '../../components/custom_date_picker.dart';
import '../../components/custom_header_section.dart';
import '../../components/custom_image_picker.dart';
import '../../components/custom_image_picker_tile.dart';
import '../../components/custom_submit_button.dart';
import '../../components/custom_textform_field.dart';
import '../../components/dropdown.dart';
import '../../components/snackbar.dart';
import '../../homepage/home_page.dart';
import '../../shared_preferences/shared_preferences.dart';
import '../confirmation_dioloag.dart';
import '../form_section_card.dart';
import 'leave_application_contoller.dart';
import 'dart:io';

class LeaveApplication extends StatefulWidget {
  const LeaveApplication({super.key});

  @override
  State<LeaveApplication> createState() => _LeaveApplicationState();
}

class _LeaveApplicationState extends State<LeaveApplication> {
  LeaveControllerForm controller = Get.put(LeaveControllerForm());
  bool isSubmitting = false;

  Map<String, dynamic>? userData;
  String? office;
  int? empId;

  Future<void> loadUserData() async {
    final data = await UserSession.getUserData();
    setState(() {
      userData = data;
      office = userData?['office_name'] ?? '';
      empId = int.tryParse(userData?['emp_id']?.toString() ?? "0") ?? 0;
    });

    if (empId != null && empId! > 0) {
      controller.fetchLeaveData(empId.toString());
      controller.loadSundayDates(empId.toString());
    }
  }

  @override
  void initState() {
    super.initState();
    print("load data");
    loadUserData();

    controller.startDateController.addListener(_updateNumberOfDays);
    controller.endDateController.addListener(_updateNumberOfDays);
  }

  // ----------------------------------------------------------------------------
  // VALIDATION ENGINE
  // ----------------------------------------------------------------------------

  void _validateLeaveDates() {
    final startDate = controller.startDate;
    final endDate = controller.endDate;
    final double? numberOfDays = double.tryParse(
      controller.numberOfLeaveController.text,
    );

    // --------------- End date before start date ----------------
    if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
      _showErrorAndClear('End date cannot be before start date');
      return;
    }

    // --------------- Half Day Validation ------------------------
    if (controller.selectedHalfDay == 'Yes') {
      if (startDate != null && endDate != null && startDate != endDate) {
        _showErrorAndClear('Half-day leave must be on the same date');
        return;
      }
    }

    // --------------- Leave Type Rules ----------------------------

    // CL RULES
    if (controller.selectedLeaveType == 'CL - Casual Leave' &&
        numberOfDays != null) {
      if (numberOfDays > controller.cl.value) {
        _showErrorAndClear("Insufficient Casual Leave (CL) balance");
        return;
      } else if (numberOfDays > 3) {
        _showErrorAndClear("Maximum 3 CL days allowed");
        return;
      }
    }

    // SL RULES
    if (controller.selectedLeaveType == 'SL - Sick Leave' &&
        numberOfDays != null) {
      if (numberOfDays > controller.sl.value) {
        _showErrorAndClear("Insufficient Sick Leave (SL) balance");
        return;
      } else if (numberOfDays > 7) {
        _showErrorAndClear("Maximum 7 SL days allowed");
        return;
      }
    }

    // EL RULES
// EL RULES
    if (controller.selectedLeaveType == 'EL - Earned Leave') {

      // ✅ Continuous date validation (no gaps allowed)
      // The calendar days from start to end must equal numberOfDays exactly.
      // This ensures user hasn't picked random/alternate dates — only a
      // straight continuous range is valid.
      if (startDate != null && endDate != null && numberOfDays != null) {
        final calendarDays = endDate.difference(startDate).inDays + 1;

        if (numberOfDays != calendarDays.toDouble()) {
          _showErrorAndClear(
            "EL must be taken on continuous dates only. "
                "No alternate or skipped days are allowed.",
          );
          return;
        }
      }

      if (numberOfDays != null) {
        // ✅ Insufficient EL balance
        if (numberOfDays > controller.el.value) {
          _showErrorAndClear("Insufficient Earned Leave (EL) balance");
          return;
        }

        // ✅ Minimum 3 EL
        if (numberOfDays < 3) {
          _showErrorAndClear("Minimum 3 EL days must be applied");
          return;
        }

        // ✅ Maximum 15 EL
        if (numberOfDays > 15) {
          _showErrorAndClear("Maximum 15 EL days allowed");
          return;
        }
      }
    }
    // CO RULES
    if (controller.selectedLeaveType == 'CO - Compensatory Leave' &&
        numberOfDays != null) {
      if (numberOfDays > 1) {
        _showErrorAndClear("Only 1 CO day is allowed");
        return;
      }
    }

    // WP = no validation
  }

  void _showErrorAndClear(String msg) {
    controller.endDate = null;
    controller.endDateController.clear();
    controller.numberOfLeaveController.clear();

    setState(() {}); // refresh UI

    showConfirmationDialog(msg);
  }

  // ----------------------------------------------------------------------------
  // UPDATE DAYS WHEN DATES CHANGE
  // ----------------------------------------------------------------------------
  void _updateNumberOfDays() {
    final start = controller.startDate;
    final end = controller.endDate;

    if (start != null && end != null) {
      final days = end.difference(start).inDays + 1;

      if (controller.selectedHalfDay == 'Yes') {
        controller.numberOfLeaveController.text = '0.5';
      } else {
        controller.numberOfLeaveController.text = days.toString();
      }

      _validateLeaveDates(); // IMPORTANT
    }
  }

  // ----------------------------------------------------------------------------
  // DIALOG
  // ----------------------------------------------------------------------------
  void showConfirmationDialog(String message) {
    Get.dialog(
      CustomAlertDialog(
        title: "Invalid",
        message: message,
        icon: Icons.warning_amber_rounded,
        buttonText: "OK",
      ),
      barrierDismissible: true,
    );
  }

  @override
  void dispose() {
    controller.startDateController.removeListener(_updateNumberOfDays);
    controller.endDateController.removeListener(_updateNumberOfDays);
    controller.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------------------
  // UI HELPERS
  // ----------------------------------------------------------------------------
  Widget _buildLeaveBalanceItem({
    required String label,
    required double count,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                count % 1 == 0 ? count.toString() : count.toString(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------------
  // UI
  // ----------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: CustomFormAppBar(
          title: "Leave Request Form",
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          centerTitle: false,
        ),
        body: Column(
          children: [
            CustomFormHeader(
              title: 'Submit Leave Request',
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
                    // ---------------------------------------------------
                    // LEAVE BALANCE
                    // ---------------------------------------------------
                    FormSectionCard(
                      icon: Icons.inventory_2_rounded,
                      color: Colors.teal.shade400,
                      label: 'Leave Balance',
                      child: Row(
                        children: [
                          Obx(
                            () => _buildLeaveBalanceItem(
                              label: 'CL',
                              count: controller.cl.value,
                              color: Colors.blue.shade600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(
                            () => _buildLeaveBalanceItem(
                              label: 'SL',
                              count: controller.sl.value,
                              color: Colors.orange.shade600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(
                            () => _buildLeaveBalanceItem(
                              label: 'EL',
                              count: controller.el.value,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // HALF DAY
                    // ---------------------------------------------------
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.access_time_rounded,
                      color: Colors.purple.shade400,
                      label: 'Half Day?',
                      child: CustomDropdown(
                        value: controller.selectedHalfDay,
                        hintText: 'Select',
                        items: const ['Yes', 'No'],
                        accentColor: Colors.purple.shade400,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              controller.selectedHalfDay = value;

                              // --- IMPORTANT RULE ---
                              if (value == 'Yes') {
                                // Remove EL & CO when half day is selected
                                if (controller.selectedLeaveType ==
                                        'EL - Earned Leave' ||
                                    controller.selectedLeaveType ==
                                        'CO - Compensatory Leave') {
                                  controller.selectedLeaveType = '';
                                }

                                controller.numberOfLeaveController.text = '0.5';

                                if (controller.startDate != null) {
                                  controller.endDate = controller.startDate;
                                  controller.endDateController.text =
                                      controller.startDateController.text;
                                }
                              } else {
                                controller.updateTotalDays();
                              }
                            });

                            _validateLeaveDates();
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // LEAVE TYPE
                    // ---------------------------------------------------
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.category_rounded,
                      color: Colors.teal.shade400,
                      label: 'Leave Type',
                      child: CustomDropdown(
                        value: controller.selectedLeaveType,
                        hintText: 'Select Leave Type',
                        items:
                            controller.selectedHalfDay == 'Yes'
                                ? [
                                  'CL - Casual Leave',
                                  'SL - Sick Leave',
                                  'WP - Without Pay',
                                ]
                                : [
                                  'CL - Casual Leave',
                                  'SL - Sick Leave',
                                  'EL - Earned Leave',
                                  'CO - Compensatory Leave',
                                  'WP - Without Pay',
                                ],
                        accentColor: Colors.teal.shade400,
                        onChanged: (value) {
                          if (value == null) return;

                          setState(() {
                            controller.selectedLeaveType = value;

                            // Extract short code like CL, SL, EL, CO, WP
                            String shortCode = value.split(" ").first;

                            // ---------------------------------------------
                            // 1️⃣ CLEAR FIELDS BASED ON CONDITIONS
                            // ---------------------------------------------

                            // If NOT CO → clear Lieu Date
                            if (shortCode != "CO") {
                              controller.selectedLieuDate = "";
                            }

                            // If NOT Sick Leave OR SL ≤ 3 → clear uploaded images
                            if (shortCode != "SL") {
                              controller.selectedImages.clear();
                            } else {
                              int days =
                                  int.tryParse(
                                    controller.numberOfLeaveController.text,
                                  ) ??
                                  0;
                              if (days <= 3) {
                                controller.selectedImages.clear();
                              }
                            }

                            // If Half Day selected but leave type changes to EL or CO → clear half-day and dates
                            if (controller.selectedHalfDay == "Yes" &&
                                (shortCode == "EL" || shortCode == "CO")) {
                              controller.selectedHalfDay = "No";
                              controller.startDateController.clear();
                              controller.endDateController.clear();
                              controller.startDate = null;
                              controller.endDate = null;
                              controller.numberOfLeaveController.clear();
                            }

                            // For WP / CL / SL when changing leave type → reset dates
                            if (shortCode == "WP" ||
                                shortCode == "CL" ||
                                shortCode == "SL") {
                              controller.startDateController.clear();
                              controller.endDateController.clear();
                              controller.startDate = null;
                              controller.endDate = null;
                              controller.numberOfLeaveController.clear();
                            }
                          });

                          _validateLeaveDates();
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // LIEU DATE (CO)
                    // ---------------------------------------------------
                    // ---------------------------------------------------
                    // LIEU DATE (CO)
                    // ---------------------------------------------------
                    if (controller.selectedLeaveType ==
                        'CO - Compensatory Leave')
                      FormSectionCard(
                        icon: Icons.calendar_today_rounded,
                        color: Colors.pink.shade400,
                        label: 'Select Lieu Date',
                        child:
                            controller.coDates.isEmpty
                                // 🔴 IF NO CO DATES → SHOW DATE PICKER
                                ? CustomDatePicker(
                                  controller: TextEditingController(
                                    text: controller.selectedLieuDate,
                                  ),
                                  hintText: "Pick Lieu Date",
                                  accentColor: Colors.pink.shade400,
                                  firstDate: DateTime.now().subtract(
                                    const Duration(days: 365),
                                  ),
                                  lastDate: DateTime.now(),

                                  onDateSelected: (String formattedDate) {
                                    if (formattedDate.isEmpty) return;

                                    setState(() {
                                      controller.selectedLieuDate =
                                          formattedDate;
                                    });
                                  },
                                )
                                // 🟢 IF CO DATES AVAILABLE → SHOW DROPDOWN
                                : CustomDropdown(
                                  value:
                                      controller.selectedLieuDate.isEmpty
                                          ? null
                                          : controller.selectedLieuDate,
                                  hintText: "Select Date",
                                  items: controller.coDates,
                                  accentColor: Colors.pink.shade400,
                                  onChanged: (value) {
                                    setState(() {
                                      controller.selectedLieuDate = value ?? '';
                                    });
                                  },
                                ),
                      ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // START DATE
                    // ---------------------------------------------------
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.calendar_today_rounded,
                      color: Colors.pink.shade400,
                      label: 'Start Date',
                      child: CustomDatePicker(
                        controller: controller.startDateController,
                        hintText: "Select Start Date",
                        accentColor: Colors.pink.shade400,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        onDateSelected: (String formattedDate) {
                          if (formattedDate.isEmpty) return;

                          try {
                            final parts = formattedDate.split('/');
                            if (parts.length != 3) return;

                            final day = int.parse(parts[0]);
                            final month = int.parse(parts[1]);
                            final year = int.parse(parts[2]);

                            final selectedDate = DateTime(year, month, day);

                            setState(() {
                              controller.startDate = selectedDate;
                              controller.updateTotalDays();

                              if (controller.selectedHalfDay == 'Yes') {
                                controller.endDate = selectedDate;
                                controller.endDateController.text =
                                    formattedDate;
                              }
                            });

                            _validateLeaveDates();
                          } catch (e) {
                            debugPrint("Invalid start date: $formattedDate");
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // END DATE
                    // ---------------------------------------------------
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.calendar_today_rounded,
                      color: Colors.pink.shade400,
                      label: 'End Date',
                      child: CustomDatePicker(
                        controller: controller.endDateController,
                        hintText:
                            controller.startDate == null
                                ? "Select Start Date first"
                                : "Select End Date",
                        accentColor: Colors.pink.shade400,

                        // THIS IS THE IMPORTANT FIX
                        firstDate: controller.startDate ?? DateTime.now(),
                        lastDate: DateTime(2100),

                        onDateSelected: (String formattedDate) {
                          if (formattedDate.isEmpty) return;

                          try {
                            final parts = formattedDate.split('/');
                            final day = int.parse(parts[0]);
                            final month = int.parse(parts[1]);
                            final year = int.parse(parts[2]);

                            final selectedDate = DateTime(year, month, day);

                            if (controller.selectedHalfDay == 'Yes') {
                              if (controller.startDate != selectedDate) {
                                Get.dialog(
                                  const CustomAlertDialog(
                                    title: "Invalid",
                                    message:
                                        "For Half Day leave, Start & End Date must be the same.",
                                    icon: Icons.warning_amber_rounded,
                                  ),
                                  barrierDismissible: true,
                                );

                                controller.endDate = controller.startDate;
                                controller.endDateController.text =
                                    controller.startDateController.text;

                                setState(() {});
                                return;
                              }
                            }

                            setState(() {
                              controller.endDate = selectedDate;
                              controller.updateTotalDays();
                            });

                            _validateLeaveDates();
                          } catch (e) {
                            debugPrint("Invalid end date: $formattedDate");
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // TOTAL DAYS
                    // ---------------------------------------------------
                    FormSectionCard(
                      icon: Icons.format_list_numbered_rounded,
                      color: Colors.orange.shade400,
                      label: 'Number of Days',
                      child: CustomTextFormField(
                        readOnly: true,
                        hintText: 'Total leave days',
                        textController: controller.numberOfLeaveController,
                        accentColor: Colors.orange.shade400,
                        textInputType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,1}$'),
                          ),
                        ],
                        onChanged: (value) {
                          _validateLeaveDates();
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // IMAGE UPLOAD
                    // ---------------------------------------------------
                    if (controller.selectedLeaveType == 'SL - Sick Leave' &&
                        (int.tryParse(
                                  controller.numberOfLeaveController.text,
                                ) ??
                                0) >
                            3) ...[
                      FormSectionCard(
                        icon: Icons.image_rounded,
                        color: Colors.teal.shade400,
                        label: 'Supporting Document (optional)',
                        child: CustomImagePickerTile(
                          onTap:
                              () => showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                builder:
                                    (ctx) => CustomImagePickerSheet(
                                      onCameraTap: () async {
                                        await controller.pickFromCamera(
                                          (fn) => setState(fn),
                                        );
                                        Navigator.pop(ctx);
                                      },
                                      onGalleryTap: () async {
                                        await controller.pickFromGallery(
                                          (fn) => setState(fn),
                                        );
                                        Navigator.pop(ctx);
                                      },
                                    ),
                              ),
                          accentColor: Colors.teal.shade400,
                          images:
                              controller.selectedImages
                                  .map((e) => e.path)
                                  .toList(),
                          onDelete: (index) {
                            setState(() {
                              controller.selectedImages.removeAt(index);
                            });
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // ---------------------------------------------------
                    // REMARKS
                    // ---------------------------------------------------
                    FormSectionCard(
                      icon: Icons.message_rounded,
                      color: Colors.orange.shade400,
                      label: 'Remarks',
                      child: CustomTextFormField(
                        hintText: 'Any comments or reason...',
                        textController:
                            controller.messageController ??
                            TextEditingController(),
                        accentColor: Colors.orange.shade400,
                        maxlines: 3,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ---------------------------------------------------
                    // SUBMIT BUTTON
                    // ---------------------------------------------------
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: SubmitButton(
                        title: "Submit Leave Request",
                        color: AppColors.primary,
                        isLoading: isSubmitting,
                        onPressed: () async {
                          setState(() => isSubmitting = true); // START LOADING

                          // 0️⃣ Validate empId to prevent crash
                          if (empId == null || empId == 0) {
                            customSnackbarPremium(
                              "Error",
                              "User session invalid. Please log in again.",
                              "error",
                            );
                            setState(() => isSubmitting = false);
                            return;
                          }

                          if (controller.selectedLeaveType ==
                              'CO - Compensatory Leave') {
                            // Only check if date is selected
                            if (controller.selectedLieuDate.isEmpty) {
                              customSnackbarPremium(
                                "Error",
                                "Please select a Lieu Date for CO Leave.",
                                "error",
                              );
                              setState(() => isSubmitting = false);
                              return;
                            }
                          }

                          if (controller.selectedHalfDay == null ||
                              controller.selectedHalfDay!.isEmpty) {
                            customSnackbarPremium(
                              "Error",
                              "Please select Half day type",
                              "error",
                            );
                            setState(() => isSubmitting = false);
                            return;
                          }

                          // 2️⃣ Validate Leave Type
                          if (controller.selectedLeaveType == null ||
                              controller.selectedLeaveType!.isEmpty) {
                            customSnackbarPremium(
                              "Error",
                              "Please select leave type",
                              "error",
                            );
                            setState(() => isSubmitting = false);
                            return;
                          }

                          // 3️⃣ Validate Dates
                          if (controller.startDate == null) {
                            customSnackbarPremium(
                              "Error",
                              "Please select Start Date",
                              "error",
                            );
                            setState(() => isSubmitting = false);
                            return;
                          }

                          if (controller.endDate == null) {
                            customSnackbarPremium(
                              "Error",
                              "Please select End Date",
                              "error",
                            );
                            setState(() => isSubmitting = false);
                            return;
                          }

                          // 🟣 HALF-DAY VALIDATION (server-side safety)
                          if (controller.selectedHalfDay == 'Yes') {
                            String shortCode =
                                controller.selectedLeaveType!.split(" ").first;

                            // ❌ EL & CO not allowed
                            if (shortCode == "EL" || shortCode == "CO") {
                              customSnackbarPremium(
                                "Error",
                                "Half Day cannot be applied for EL or CO.",
                                "error",
                              );
                              setState(() => isSubmitting = false);
                              return;
                            }

                            // ❌ Start & end must match
                            if (controller.startDate!
                                    .difference(controller.endDate!)
                                    .inDays !=
                                0) {
                              customSnackbarPremium(
                                "Error",
                                "For Half-Day leave, Start & End Date must be the same.",
                                "error",
                              );
                              setState(() => isSubmitting = false);
                              return;
                            }

                            // ❌ Must be exactly 0.5
                            if (controller.numberOfLeaveController.text
                                    .trim() !=
                                "0.5") {
                              customSnackbarPremium(
                                "Error",
                                "Half-Day leave must be exactly 0.5 day.",
                                "error",
                              );
                              setState(() => isSubmitting = false);
                              return;
                            }
                          }

                          // 4️⃣ Validate number of days
                          if (controller.numberOfLeaveController.text
                              .trim()
                              .isEmpty) {
                            customSnackbarPremium(
                              "Error",
                              "Unable to calculate Number of Days",
                              "error",
                            );
                            setState(() => isSubmitting = false);
                            return;
                          }

                          // Date helpers
                          String formatDate(DateTime date) {
                            return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
                          }

                          DateTime parseDate(String d) {
                            final p = d.split('/');
                            return DateTime(
                              int.parse(p[2]),
                              int.parse(p[1]),
                              int.parse(p[0]),
                            );
                          }

                          final startDate = parseDate(
                            controller.startDateController.text,
                          );
                          final endDate = parseDate(
                            controller.endDateController.text,
                          );

                          // Short code
                          String shortCode =
                              controller.selectedLeaveType!.split(" ").first;

                          // 🔥 API CALL
                          var result = await ApiHelper().insertLeaveRequest(
                            half:
                                controller.selectedHalfDay == 'Yes'
                                    ? '0.5'
                                    : '1',
                            leaveType: shortCode,
                            compOff:
                                shortCode == "CO"
                                    ? controller.selectedLieuDate
                                    : 'NA',
                            startDate: formatDate(startDate),
                            endDate: formatDate(endDate),
                            numberOfLeaves:
                                controller.numberOfLeaveController.text,
                            message: controller.messageController?.text ?? "",
                            imageFiles:
                                (shortCode == 'SL' &&
                                        (int.tryParse(
                                                  controller
                                                      .numberOfLeaveController
                                                      .text,
                                                ) ??
                                                0) >
                                            3)
                                    ? controller.selectedImages
                                        .map((e) => File(e.path))
                                        .toList()
                                    : null,
                            uid: empId!,
                          );

                          setState(() => isSubmitting = false); // STOP LOADING

                          // API Response
                          if (result != null && result["status"] == 1) {
                            customSnackbarPremium(
                              "Success",
                              result["message"] ?? "Success",
                              "success",
                            );
                            controller.clearFields();
                            Get.offAll(() => HomePage());
                          } else {
                            customSnackbarPremium(
                              "Failed",
                              result?["message"] ?? "Something went wrong!",
                              "error",
                            );
                          }
                        },
                      ),
                    ),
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
