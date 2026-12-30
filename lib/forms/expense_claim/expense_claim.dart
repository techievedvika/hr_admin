import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/components/color_const.dart';
import 'package:online17000ft_new/components/custom_textform_field.dart';
import 'package:online17000ft_new/forms/expense_claim/expense_claim_controller.dart';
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
import '../../modals/expense_claim_items.dart';
import 'expense_display_card.dart';

class ExpenseClaim extends StatefulWidget {
  const ExpenseClaim({super.key});

  @override
  State<ExpenseClaim> createState() => _ExpenseClaimState();
}

class _ExpenseClaimState extends State<ExpenseClaim> {
  List<ExpenseItem> addedExpenses = [];
  bool showExpenses = false;

  final ExpenseClaimController controller = ExpenseClaimController();
  Map<String, dynamic>? userData;
  String? office;
  int? empId;

  Future<void> loadUserData() async {
    final data = await UserSession.getUserData();
    userData = data;
    office = userData?['office_name'] ?? '';
    empId = int.tryParse(userData?['emp_id'].toString() ?? "0") ?? 0;
    setState(() {});
  }

  Future<void> loadData() async {
    await controller.loadExpenseHeads();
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
            Navigator.of(sheetContext).pop();
          },

          onGalleryTap: () async {
            await controller.pickFromGallery((fn) => setState(fn));
            Navigator.of(sheetContext).pop();
          },

          onPdfTap: () async {
            await controller.pickPdf((fn) => setState(fn));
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
          title: "Expense Claim Form",
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          centerTitle: false,
        ),
        body: Column(
          children: [
            CustomFormHeader(
              title: 'Submit Expense Claim Form',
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
                    // DATE
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.calendar_today_rounded,
                      color: Colors.pink.shade400,
                      label: 'Expense Date',
                      child: CustomDatePicker(
                        allowFutureDates: false,
                        controller: controller.dateController,
                        hintText: "Select Date",
                        accentColor: Colors.pink.shade400,
                        onDateSelected: (_) => setState(() {}),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // EXPENSE HEAD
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
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // AMOUNT
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.currency_rupee_rounded,
                      color: Colors.orange.shade400,
                      label: 'Amount',
                      child: CustomTextFormField(
                        hintText: 'Enter Amount',
                        textController: controller.amountController,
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

                    // DESCRIPTION
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.description_rounded,
                      color: Colors.indigo.shade400,
                      label: 'Description',
                      child: CustomTextFormField(
                        hintText: 'Enter Description',
                        textController: controller.descriptionController,
                        maxlines: 2,
                        accentColor: Colors.indigo.shade400,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // UPLOAD IMAGE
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

                    const SizedBox(height: 24),

                    // ADD BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: SubmitButton(
                        title: "Add",
                        color: AppColors.primary,
                        onPressed: () async {
                          String? validate(ExpenseClaimController c) {
                            if (c.dateController.text.isEmpty) {
                              return "Date is required";
                            }
                            if (c.selectedExpenseHead == null ||
                                c.selectedExpenseHead!.isEmpty) {
                              return "Please select Expense Head";
                            }
                            if (c.amountController.text.isEmpty) {
                              return "Amount is required";
                            }
                            if (c.descriptionController.text.isEmpty) {
                              return "Expense Description is required";
                            }
                            if (c.selectedImages.isEmpty) {
                              return "Please upload at least one Image";
                            }
                            return null;
                          }

                          String? error = validate(controller);

                          if (error != null) {
                            customSnackbarPremium("Error", error, "error");
                            return;
                          }

                          // ADD TO LIST
                          addedExpenses.add(
                            ExpenseItem(
                              date: DateFormatterHelper.formatToYMD(
                                controller.dateController.text,
                              ),
                              head: controller.selectedExpenseHead!,
                              amount: controller.amountController.text,
                              description:
                                  controller.descriptionController.text,
                              images:
                                  controller.selectedImages
                                      .map((e) => e.path)
                                      .toList(),
                            ),
                          );

                          setState(() {});

                          // CLEAR FORM
                          controller.clearForm();
                          controller.amountController.clear();
                          controller.descriptionController.clear();

                          customSnackbarPremium(
                            "Success",
                            "Expense Added!",
                            "success",
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SUBMIT BUTTON
                    if (addedExpenses.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        height: 54,

                        child: Obx(
                          () => SubmitButton(
                            isLoading: controller.isLoading.value,
                            title: "Submit",
                            color: Colors.green,
                            onPressed: () async {
                              if (addedExpenses.isEmpty) {
                                customSnackbarPremium(
                                  "Error",
                                  "No expenses added",
                                  "error",
                                );
                                return;
                              }

                              controller.isLoading.value = true;

                              dynamic finalResult;

                              for (var e in addedExpenses) {
                                var result = await ApiHelper()
                                    .insertExpenseClaim(
                                      date: e.date ?? "",
                                      expenseHead: e.head ?? "",
                                      amount: e.amount ?? "",
                                      description: e.description ?? "",
                                      uid: empId!,
                                      imageFiles:
                                          e.images
                                              .map((path) => File(path))
                                              .toList(),
                                    );

                                finalResult = result;
                              }

                              controller.isLoading.value = false;

                              if (finalResult != null &&
                                  finalResult["status"] == 1) {
                                // SUCCESS SNACKBAR
                                customSnackbarPremium(
                                  "Success",
                                  finalResult["message"] ?? "Success",
                                  "success",
                                );

                                // Clear list & go home
                                addedExpenses.clear();
                                Get.offAll(() => HomePage());
                              } else {
                                // FAILURE SNACKBAR
                                customSnackbarPremium(
                                  "Failed",
                                  finalResult?["message"] ??
                                      "Something went wrong!",
                                  "error",
                                );
                              }
                            },
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),

                    // SHOW ADDED EXPENSES
                    if (addedExpenses.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                showExpenses = !showExpenses;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 4,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Added Expenses",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Icon(
                                    showExpenses
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    size: 28,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 300),
                            crossFadeState:
                                showExpenses
                                    ? CrossFadeState.showFirst
                                    : CrossFadeState.showSecond,
                            firstChild: Column(
                              children:
                                  addedExpenses.asMap().entries.map((entry) {
                                    int index = entry.key;
                                    ExpenseItem item = entry.value;

                                    return ExpenseDisplayCard(
                                      date: item.date,
                                      head: item.head,
                                      amount: item.amount,
                                      description: item.description,
                                      images: item.images,
                                      onDelete: () {
                                        setState(() {
                                          addedExpenses.removeAt(index);
                                        });
                                      },
                                    );
                                  }).toList(),
                            ),
                            secondChild: const SizedBox.shrink(),
                          ),
                        ],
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
