import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/components/color_const.dart';
import 'package:online17000ft_new/components/custom_textform_field.dart';
import '../../api_helper/api.dart';
import '../../components/custom_appbar.dart';
import '../../components/custom_date_picker.dart';
import '../../components/custom_header_section.dart';
import '../../components/custom_image_picker.dart';
import '../../components/custom_image_picker_tile.dart'
    show CustomImagePickerTile;
import '../../components/custom_loader.dart';
import '../../components/custom_submit_button.dart';
import '../../components/date_formatter.dart';
import '../../components/dropdown.dart';
import '../../components/snackbar.dart';
import '../../homepage/home_page.dart';
import '../../shared_preferences/shared_preferences.dart';
import '../form_section_card.dart';
import 'expense_form_controller.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key});

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final ExpenseFormController controller = ExpenseFormController();
  Map<String, dynamic>? userData;
  String? office;
  int? empId;

  Future<void> loadUserData() async {
    final data = await UserSession.getUserData();
    userData = data;
    office = userData?['office_name'] ?? '';
    controller.centerController.text = office!;

    empId = int.tryParse(userData?['emp_id'].toString() ?? "0") ?? 0;
    await controller.loadTourIds(empId!);
  }

  Future<void> loadData() async {
    await controller.loadVendors();
    await controller.loadExpenseHeads();
    await controller.loadPrograms();
    await controller.loadPaymentType();
    await controller.loadEmployees();
    await controller.loadPaymentMode();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadUserData();
    loadData();
  }

  void _showImagePickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return CustomImagePickerSheet(
          onCameraTap: () async {
            await controller.pickFromCamera((fn) => setState(fn));

            // CLOSE ONLY THE SHEET
            Navigator.of(sheetContext).pop();
          },
          onGalleryTap: () async {
            await controller.pickFromGallery((fn) => setState(fn));

            // CLOSE ONLY THE SHEET
            Navigator.of(sheetContext).pop();
          },
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: CustomFormAppBar(
          title: "Expense Form",
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          centerTitle: false,
        ),

        body: Column(
          children: [
            CustomFormHeader(
              title: 'Submit Expense',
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
                    // ==========================
                    // CENTER NAME
                    // ==========================
                    FormSectionCard(
                      icon: Icons.business_rounded,
                      color: Colors.blue.shade400,
                      label: 'Center Name',
                      child: CustomTextFormField(
                        hintText: 'Enter Center Name',
                        readOnly: true,
                        textController: controller.centerController,
                        accentColor: Colors.blue.shade400,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ==========================
                    // TOUR ID
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.confirmation_number_rounded,
                      color: Colors.purple.shade400,
                      label: 'Tour ID',
                      child: Obx(() {
                        return controller.isTourLoading.value
                            ? DropdownLoader(
                              accentColor: Colors.purple.shade400,
                            )
                            : CustomDropdown(
                              value: controller.selectedTourId,
                              hintText: 'Select Tour ID',
                              items: ['NA', ...controller.tourIds],
                              accentColor: Colors.purple.shade400,
                              onChanged: (String? newValue) {
                                setState(() {
                                  controller.selectedTourId = newValue;
                                  controller.tourIdController.text =
                                      newValue ?? '';
                                });
                              },
                            );
                      }),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // VENDOR NAME
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.store_rounded,
                      color: Colors.teal.shade400,
                      label: 'Vendor Name',
                      child: CustomDropdown(
                        value: controller.selectedVendorName,
                        hintText: 'Select Vendor Name',
                        items: controller.vendorNames,
                        accentColor: Colors.teal.shade400,
                        onChanged: (String? newValue) {
                          setState(() {
                            controller.selectedVendorName = newValue;
                          });

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            FocusManager.instance.primaryFocus?.unfocus();
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ================
                    // INVOICE NO
                    // ================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.receipt_rounded,
                      color: Colors.orange.shade400,
                      label: 'Invoice No',
                      child: CustomTextFormField(
                        hintText: 'Enter Invoice No',
                        textController: controller.invoiceNoController,
                        accentColor: Colors.orange.shade400,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ==========================
                    // DATE OF INVOICE
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.calendar_today_rounded,
                      color: Colors.pink.shade400,
                      label: 'Date of Invoice',
                      child: CustomDatePicker(
                        controller: controller.invoiceDateController,
                        allowFutureDates: false,
                        hintText: "Select Date",
                        accentColor: Colors.pink.shade400,
                        onDateSelected: (_) => setState(() {}),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // INVOICE AMOUNT
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.currency_rupee_rounded,
                      color: Colors.orange.shade400,
                      label: 'Invoice Amount',
                      child: CustomTextFormField(
                        hintText: 'Enter Amount',
                        textController: controller.invoiceAmountController,
                        accentColor: Colors.orange.shade400,
                        textInputType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,6}$'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // DESCRIPTION
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.description_rounded,
                      color: Colors.indigo.shade400,
                      label: 'Expense Description',
                      child: CustomTextFormField(
                        hintText: 'Enter Expense Description',
                        textController: controller.descriptionController,
                        maxlines: 2,
                        accentColor: Colors.indigo.shade400,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // EXPENSE HEAD
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.account_balance_wallet_rounded,
                      color: Colors.teal.shade400,
                      label: 'Expense Head',
                      child: CustomDropdown(
                        value: controller.selectedExpenseHead,
                        hintText: 'Select Expense Head',
                        items: controller.expenseHeadList,
                        accentColor: Colors.teal.shade400,
                        onChanged: (String? newValue) {
                          setState(() {
                            controller.selectedExpenseHead = newValue;
                          });

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            FocusManager.instance.primaryFocus?.unfocus();
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // PROGRAM NAME
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.school_rounded,
                      color: Colors.deepPurple.shade400,
                      label: 'Programme Name',
                      child:
                          controller.isProgramLoading
                              ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(),
                              )
                              : CustomDropdown(
                                value: controller.selectedProgrammeName,
                                hintText: 'Select Programme Name',
                                items:
                                    controller.programNameList.isEmpty
                                        ? ['No Programs Found']
                                        : controller.programNameList,
                                accentColor: Colors.deepPurple.shade400,
                                onChanged: (String? newValue) {
                                  setState(() {
                                    controller.selectedProgrammeName = newValue;
                                  });

                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                  });
                                },
                              ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // EXPENSE BY
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.person_rounded,
                      color: Colors.cyan.shade400,
                      label: 'Expense By',
                      child: CustomDropdown(
                        value: controller.selectedExpenseBy,
                        hintText:
                            controller.isEmployeeLoading
                                ? "Loading..."
                                : "Select Expense By",
                        items: controller.employeeNameList,
                        accentColor: Colors.cyan.shade400,
                        onChanged: (String? selectedName) {
                          setState(() {
                            controller.selectedExpenseBy = selectedName;

                            final emp = controller.employeeList.firstWhere(
                              (e) =>
                                  "${e.firstName} ${e.lastName}".trim() ==
                                  selectedName,
                            );

                            controller.selectedExpenseById = emp.employeeId;
                          });
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            FocusManager.instance.primaryFocus?.unfocus();
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // UPLOAD IMAGE
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.image_rounded,
                      color: Colors.teal.shade400,
                      label: 'Upload Image',
                      child: CustomImagePickerTile(
                        onTap: () => _showImagePickerSheet(context),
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

                    const SizedBox(height: 16),

                    // ==========================
                    // PAYMENT TYPE
                    // ==========================
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.payment_rounded,
                      color: Colors.amber.shade700,
                      label: 'Payment Type',
                      child: CustomDropdown(
                        value: controller.selectedPaymentType,
                        hintText: 'Select Payment Type',
                        items: controller.paymentTypeList,
                        accentColor: Colors.amber.shade700,
                        onChanged: (String? newValue) {
                          setState(() {
                            controller.selectedPaymentType = newValue;

                            if (newValue == "Pending") {
                              controller.paymentDateController.clear();
                              controller.selectedPaidBy = null;
                              controller.paidAmountController.clear();
                              controller.selectedModeOfPayment = null;
                              controller.chequeNoController.clear();
                              controller.referenceNoController.clear();
                            }
                          });
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            FocusManager.instance.primaryFocus?.unfocus();
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==========================
                    // ONLY WHEN PAYMENT NOT PENDING
                    // ==========================
                    if (controller.selectedPaymentType != "Pending") ...[
                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.calendar_today_rounded,
                        color: Colors.pink.shade400,
                        label: 'Date Of Payment',
                        child: CustomDatePicker(
                          controller: controller.paymentDateController,
                          allowFutureDates: false,
                          hintText: "Date of Payment",
                          accentColor: Colors.pink.shade400,
                          onDateSelected: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.account_circle_rounded,
                        color: Colors.blue.shade400,
                        label: 'Paid By',
                        child: CustomDropdown(
                          value: controller.selectedPaidBy,
                          hintText:
                              controller.isEmployeeLoading
                                  ? "Loading..."
                                  : "Select Paid By",
                          items: controller.employeeNameList,
                          accentColor: Colors.blue.shade400,
                          onChanged: (String? selectedName) {
                            setState(() {
                              controller.selectedPaidBy = selectedName;

                              final emp = controller.employeeList.firstWhere(
                                (e) =>
                                    "${e.firstName} ${e.lastName}".trim() ==
                                    selectedName,
                              );

                              controller.selectedPaidById = emp.employeeId;
                            });

                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              FocusManager.instance.primaryFocus?.unfocus();
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.currency_rupee_rounded,
                        color: Colors.orange.shade400,
                        label: 'Paid Amount',
                        child: CustomTextFormField(
                          hintText: 'Enter Amount',
                          textController: controller.paidAmountController,
                          accentColor: Colors.orange.shade400,
                          textInputType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,6}$'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.credit_card_rounded,
                        color: Colors.deepOrange.shade400,
                        label: 'Mode Of Payment',
                        child: CustomDropdown(
                          value: controller.selectedModeOfPayment,
                          hintText: 'Select Mode of Payment',
                          items: controller.paymentModeList,
                          accentColor: Colors.deepOrange.shade400,
                          onChanged: (String? newValue) {
                            setState(() {
                              controller.selectedModeOfPayment = newValue;
                              controller.chequeNoController.clear();
                              controller.referenceNoController.clear();
                            });

                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              FocusManager.instance.primaryFocus?.unfocus();
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (controller.selectedModeOfPayment == "Cheque") ...[
                        FormSectionCard(
                          isRequired: true,
                          icon: Icons.receipt_long_rounded,
                          color: Colors.blue.shade400,
                          label: 'Cheque No',
                          child: CustomTextFormField(
                            hintText: 'Enter Cheque Number',
                            textController: controller.chequeNoController,
                            accentColor: Colors.blue.shade400,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (controller.selectedModeOfPayment ==
                          "Bank Transfer") ...[
                        FormSectionCard(
                          isRequired: true,
                          icon: Icons.numbers_rounded,
                          color: Colors.green.shade400,
                          label: 'Reference No',
                          child: CustomTextFormField(
                            hintText: 'Enter Reference Number',
                            textController: controller.referenceNoController,
                            accentColor: Colors.green.shade400,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],

                    const SizedBox(height: 24),

                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: SubmitButton(
                          title: "Submit Expense",
                          isLoading: controller.isLoading.value,
                          color: AppColors.primary,
                          onPressed: () async {
                            // Validate all required fields one-by-one
                            String? validateExpenseForm(
                              ExpenseFormController c,
                            ) {
                              // -------- BASIC FIELDS ----------
                              if (c.centerController.text.isEmpty) {
                                return "Center/Office is required";
                              }

                              if (c.selectedTourId == null ||
                                  c.selectedTourId!.isEmpty) {
                                return "Please select a Tour ID";
                              }

                              if (c.selectedVendorName == null ||
                                  c.selectedVendorName!.isEmpty) {
                                return "Please select a Vendor";
                              }

                              if (c.invoiceNoController.text.isEmpty) {
                                return "Invoice Number is required";
                              }

                              if (c.invoiceDateController.text.isEmpty) {
                                return "Invoice Date is required";
                              }

                              if (c.invoiceAmountController.text.isEmpty) {
                                return "Invoice Amount is required";
                              }

                              if (c.selectedExpenseHead == null ||
                                  c.selectedExpenseHead!.isEmpty) {
                                return "Please select Expense Head";
                              }

                              if (c.descriptionController.text.isEmpty) {
                                return "Expense Description is required";
                              }

                              if (c.selectedProgrammeName == null ||
                                  c.selectedProgrammeName!.isEmpty) {
                                return "Please select Programme";
                              }

                              if (c.selectedExpenseBy == null ||
                                  c.selectedExpenseBy!.isEmpty) {
                                return "Please select Expense By";
                              }

                              if (c.selectedImages.isEmpty) {
                                return "Please upload at least one Image";
                              }

                              if (c.selectedPaymentType == null ||
                                  c.selectedPaymentType!.isEmpty) {
                                return "Please select Type of Payment";
                              }

                              // -------- PAYMENT VALIDATION (ONLY IF NOT PENDING) ----------
                              if (c.selectedPaymentType != "Pending") {
                                if (c.paymentDateController.text.isEmpty) {
                                  return "Payment Date is required";
                                }

                                if (c.selectedPaidBy == null ||
                                    c.selectedPaidBy!.isEmpty) {
                                  return "Please select Paid By";
                                }

                                if (c.paidAmountController.text.isEmpty) {
                                  return "Paid Amount is required";
                                }

                                if (c.selectedModeOfPayment == null ||
                                    c.selectedModeOfPayment!.isEmpty) {
                                  return "Please select Mode of Payment";
                                }

                                // ---- Mode Specific Validation ----
                                if (c.selectedModeOfPayment == "Cheque") {
                                  if (c.chequeNoController.text.isEmpty) {
                                    return "Cheque Number is required";
                                  }
                                }

                                if (c.selectedModeOfPayment ==
                                    "Bank Transfer") {
                                  if (c.referenceNoController.text.isEmpty) {
                                    return "Reference Number is required";
                                  }
                                }
                              }

                              return null; // All Good
                            }

                            String? error = validateExpenseForm(controller);

                            if (error != null) {
                              customSnackbarPremium("Error", error, "error");
                              return;
                            }

                            // Start loading indicator
                            controller.isLoading.value = true;

                            var result = await ApiHelper().insertExpense(
                              office: controller.centerController.text,
                              tourId: controller.selectedTourId ?? "",
                              vendorName: controller.selectedVendorName ?? "",
                              invoiceNo: controller.invoiceNoController.text,
                              dateOfInvoice: DateFormatterHelper.formatToYMD(
                                controller.invoiceDateController.text,
                              ),

                              invoiceAmt:
                                  controller.invoiceAmountController.text,
                              expenseDescription:
                                  controller.descriptionController.text,
                              expenseHead: controller.selectedExpenseHead ?? "",
                              program: controller.selectedProgrammeName ?? "",
                              expenseBy: controller.selectedExpenseBy ?? "",
                              imageFiles:
                                  controller.selectedImages
                                      .map((e) => File(e.path))
                                      .toList(),

                              typeOfPayment:
                                  controller.selectedPaymentType ?? "Pending",
                              paymentDate:
                                  controller.paymentDateController.text.isEmpty
                                      ? "NA"
                                      : DateFormatterHelper.formatToYMD(
                                        controller.paymentDateController.text,
                                      ),

                              paidBy: controller.selectedPaidBy ?? "NA",
                              paidAmt:
                                  controller.paidAmountController.text.isEmpty
                                      ? "0"
                                      : controller.paidAmountController.text,
                              modeOfPayment: controller.selectedModeOfPayment,
                              refNo: controller.referenceNoController.text,
                              chequeNo: controller.chequeNoController.text,
                              uid: empId!,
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
