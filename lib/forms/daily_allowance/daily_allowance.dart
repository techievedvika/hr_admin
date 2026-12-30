import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/components/color_const.dart';
import 'package:online17000ft_new/components/responsive_helper.dart';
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
import 'daily_allowance_controller.dart';

class DailyAllowance extends StatefulWidget {
  const DailyAllowance({super.key});

  @override
  State<DailyAllowance> createState() => _DailyAllowanceState();
}

class _DailyAllowanceState extends State<DailyAllowance> {
  final DailyAllowanceController controller = DailyAllowanceController();
  Map<String, dynamic>? userData;
  bool showLocationFields = false;
  List<DateTime> dateRange = [];
  Map<String, bool> dayChecked = {};
  Map<String, bool> nightChecked = {};
  Map<String, bool> mealChecked = {};
  int get totalDaysSelected => dayChecked.values.where((v) => v == true).length;
  bool isSubmitting = false;

  int get totalNightsSelected =>
      nightChecked.values.where((v) => v == true).length;

  int get totalDA =>
      (totalDaysSelected + totalNightsSelected) * controller.daRate;

  Future<void> loadUserData() async {
    final data = await UserSession.getUserData();
    userData = data;

    final empId = int.tryParse(userData?['emp_id'].toString() ?? "0") ?? 0;
    await controller.loadEmployeeDa(empId);

    await controller.loadTourIds(empId);
  }

  Future<void> loadData() async {
    controller.loadStates();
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

  bool isDateLoading = false;

  void clearAllDAFields() {
    // Clear TextControllers
    controller.fromDateController.clear();
    controller.toDateController.clear();
    controller.noOfDaysController.clear();
    controller.noOfNightController.clear();
    controller.placeVisitController.clear();
    controller.purposeVisitController.clear();
    controller.remarksController.clear();
    controller.daController.clear();

    // Clear dropdowns / selections
    controller.selectedState = null;
    controller.selectedDistrict = null;
    controller.selectedBlock = null;

    // Clear dynamic lists
    dateRange = [];
    dayChecked = {};
    nightChecked = {};
    mealChecked = {};

    // UI Reset
    showLocationFields = false;

    setState(() {}); // Refresh screen
  }

  bool get isNA => controller.selectedTourId == "NA";

  String _dateKey(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  // Builds the Day/Night/Meal rows from the From and To dates.
  // Selections already made are kept for dates that stay in the range.
  void _buildDateRange() {
    final fromText = controller.fromDateController.text;
    final toText = controller.toDateController.text;
    final start = fromText.isEmpty ? null : controller.parseDate(fromText);
    final end = toText.isEmpty ? null : controller.parseDate(toText);

    final dates = <DateTime>[];
    if (start != null && end != null) {
      if (end.isBefore(start)) {
        // From was moved past To, so To must be picked again
        controller.toDateController.clear();
      } else {
        DateTime current = start;
        while (!current.isAfter(end)) {
          dates.add(current);
          current = DateTime(current.year, current.month, current.day + 1);
        }
      }
    }

    final oldDay = dayChecked;
    final oldNight = nightChecked;
    final oldMeal = mealChecked;

    dateRange = dates;
    dayChecked = {
      for (final d in dates) _dateKey(d): oldDay[_dateKey(d)] ?? false,
    };
    nightChecked = {
      for (final d in dates) _dateKey(d): oldNight[_dateKey(d)] ?? false,
    };
    mealChecked = {
      for (final d in dates) _dateKey(d): oldMeal[_dateKey(d)] ?? false,
    };
  }

  int _getSummaryDA() {
    int total = 0;

    dateRange.forEach((date) {
      final key = _dateKey(date);

      bool isDay = dayChecked[key] ?? false;
      bool isNight = nightChecked[key] ?? false;
      bool isMeal = mealChecked[key] ?? false;

      // For NA the rate depends on the city, so it is 0 until one is chosen
      int baseRate =
          isNA
              ? (controller.selectedDistrict == null
                  ? 0
                  : controller.stateDaRate)
              : controller.daRate;

      int dailyDA = 0;

      // ------ APPLY RULES ------
      if (isDay && isNight) {
        dailyDA = baseRate * 2; // Day + Night = double DA
      } else if (isDay || isNight) {
        dailyDA = baseRate; // Only Day or Night = single DA
      }

      // Meal → Half the DA only for this day
      if (dailyDA > 0 && isMeal) {
        dailyDA = (dailyDA / 2).round();
      }

      total += dailyDA;
    });

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: CustomFormAppBar(
          title: "Daily Allowance Form",
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          centerTitle: false,
        ),

        body: Column(
          children: [
            CustomFormHeader(
              title: 'Submit Daily Allowance',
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
                    // Tour Type
                    FormSectionCard(
                      isRequired: true,
                      icon: Icons.travel_explore,
                      color: Colors.teal.shade400,
                      label: 'Tour Type',
                      child: CustomDropdown(
                        value: controller.selectedTourType, // UI will show this
                        hintText: 'Select Tour Type',
                        items: ['In Station', 'Out Station'],
                        accentColor: Colors.teal.shade400,
                        onChanged: (String? newValue) {
                          setState(() {
                            controller.selectedTourType =
                                newValue; // SHOW this text in UI

                            // STORE backend-friendly format
                            controller.selectedTourTypeValue = newValue
                                ?.replaceAll(" ", ""); // InStation / OutStation
                          });
                        },
                      ),
                    ),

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
                              onChanged: (String? newValue) async {
                                // 🔥 Always clear everything whenever Tour ID changes
                                clearAllDAFields();

                                setState(() {
                                  controller.selectedTourId = newValue;
                                  controller.tourIdController.text =
                                      newValue ?? '';
                                });

                                // ----------------------------------------
                                // CASE 1: NA SELECTED → MANUAL ENTRY MODE
                                // ----------------------------------------
                                if (newValue == "NA") {
                                  setState(() {
                                    showLocationFields = true;
                                  });

                                  return;
                                }

                                // ----------------------------------------
                                // CASE 2: Valid Tour → Auto Fill
                                // ----------------------------------------
                                setState(
                                  () => isDateLoading = true,
                                ); // 🔥 Start loader for From & To dates

                                final selectedTour =
                                    controller.tourIds.contains(newValue)
                                        ? (await ApiHelper.getDailyAllowance(
                                          int.parse(userData?['emp_id']),
                                        )).firstWhere(
                                          (tour) => tour.tourId == newValue,
                                        )
                                        : null;

                                if (selectedTour != null) {
                                  setState(() {
                                    controller.fromDateController.text =
                                        selectedTour.dateFrom;
                                    controller.toDateController.text =
                                        selectedTour.dateTo;
                                    controller.calculateNumberOfDays();
                                    _buildDateRange();
                                  });
                                }

                                // 🔥 TURN OFF DATE LOADER
                                setState(() => isDateLoading = false);
                              },
                            );
                      }),
                    ),

                    const SizedBox(height: 16),
                    AbsorbPointer(
                      absorbing: controller.selectedTourId != "NA",

                      child: FormSectionCard(
                        isRequired: true,
                        icon: Icons.calendar_today_rounded,
                        color: Colors.pink.shade400,
                        label: 'From',
                        child:
                            isDateLoading
                                ? DropdownLoader(
                                  accentColor: Colors.pink.shade400,
                                )
                                : CustomDatePicker(
                                  controller: controller.fromDateController,
                                  hintText: "Select Date",
                                  accentColor: Colors.pink.shade400,
                                  allowFutureDates: false,
                                  onDateSelected: (_) {
                                    setState(() {
                                      controller.calculateNumberOfDays();
                                      _buildDateRange();
                                    });
                                  },
                                ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AbsorbPointer(
                      absorbing: controller.selectedTourId != "NA",

                      child: FormSectionCard(
                        isRequired: true,
                        icon: Icons.calendar_today_rounded,
                        color: Colors.pink.shade400,
                        label: 'To',
                        child:
                            isDateLoading
                                ? DropdownLoader(
                                  accentColor: Colors.pink.shade400,
                                )
                                : CustomDatePicker(
                                  controller: controller.toDateController,
                                  hintText: "Select Date",
                                  allowFutureDates: false,
                                  accentColor: Colors.pink.shade400,
                                  firstDate:
                                      controller.fromDateController.text.isEmpty
                                          ? null
                                          : controller.parseDate(
                                            controller.fromDateController.text,
                                          ),
                                  onDateSelected: (_) {
                                    setState(() {
                                      controller.calculateNumberOfDays();
                                      _buildDateRange();
                                    });
                                  },
                                ),
                      ),
                    ),

                    if (showLocationFields) ...[
                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.location_city_rounded,
                        color: Colors.purple.shade400,
                        label: 'State',
                        child:
                            controller.isStateLoading
                                ? DropdownLoader(
                                  accentColor: Colors.purple.shade400,
                                )
                                : CustomDropdown(
                                  value: controller.selectedState,
                                  hintText: 'Select State',
                                  items: controller.statesList,
                                  accentColor: Colors.purple.shade400,
                                  onChanged: (String? newValue) async {
                                    setState(() {
                                      controller.selectedState = newValue;
                                      controller.selectedDistrict =
                                          null; // reset city
                                    });

                                    // Load districts for state
                                    await controller.loadDistricts(newValue!);
                                    setState(() {});
                                  },
                                ),
                      ),
                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.map_rounded,
                        color: Colors.teal.shade400,
                        label: 'City',
                        child:
                            controller.isDistrictLoading
                                ? DropdownLoader(
                                  accentColor: Colors.teal.shade400,
                                )
                                : CustomDropdown(
                                  value: controller.selectedDistrict,
                                  hintText: 'Select City',
                                  items: controller.districts,
                                  accentColor: Colors.teal.shade400,
                                  onChanged: (String? newValue) async {
                                    setState(() {
                                      controller.selectedDistrict = newValue;
                                    });
                                    final empId =
                                        int.tryParse(
                                          userData?['emp_id'].toString() ?? "0",
                                        ) ??
                                        0;
                                    await controller.loadStateDa(
                                      empId,
                                      controller.selectedState!,
                                      newValue!,
                                    );

                                    setState(() {
                                      controller.selectedBlock =
                                          null; // reset district
                                    });
                                  },
                                ),
                      ),
                    ],

                    if (controller.selectedTourId != null &&
                        dateRange.isNotEmpty) ...[
                      const SizedBox(height: 20),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.calendar_today_rounded,
                        color: Colors.blue.shade400,
                        label: 'Select Date for Daily Allowance',
                        child: Column(
                          children: [
                            // ===================== HEADER =====================
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue.shade50,
                                    Colors.blue.shade100.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  // DATE HEADER
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      "Date",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                  ),

                                  // DAY HEADER
                                  SizedBox(
                                    width: 60,
                                    child: Center(
                                      child: Text(
                                        "Day",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: Colors.amber.shade900,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // NIGHT HEADER
                                  SizedBox(
                                    width: 60,
                                    child: Center(
                                      child: Text(
                                        "Night",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: Colors.indigo.shade900,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // MEAL HEADER
                                  SizedBox(
                                    width: 60,
                                    child: Center(
                                      child: Text(
                                        "Meal",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: Colors.green.shade900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // ===================== DATE ROWS =====================
                            ...dateRange.map((dt) {
                              final key =
                                  "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    // DATE COLUMN
                                    Expanded(
                                      flex: 3,
                                      child: Row(
                                        children: [
                                          Text(
                                            "${dt.day}/${dt.month}/${dt.year}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // ================= DAY CHECKBOX =================
                                    SizedBox(
                                      width: 60,
                                      child: Center(
                                        child: Checkbox(
                                          activeColor: Colors.amber.shade600,
                                          value: dayChecked[key] ?? false,
                                          onChanged: (v) {
                                            setState(() {
                                              dayChecked[key] = v!;
                                            });
                                          },
                                        ),
                                      ),
                                    ),

                                    // ================= NIGHT CHECKBOX =================
                                    SizedBox(
                                      width: 60,
                                      child: Center(
                                        child: Checkbox(
                                          activeColor: Colors.indigo.shade600,
                                          value: nightChecked[key] ?? false,
                                          onChanged: (v) {
                                            setState(() {
                                              nightChecked[key] = v!;
                                            });
                                          },
                                        ),
                                      ),
                                    ),

                                    // ================= MEAL CHECKBOX =================
                                    SizedBox(
                                      width: 60,
                                      child: Center(
                                        child: Checkbox(
                                          activeColor: Colors.green.shade600,
                                          value: mealChecked[key] ?? false,
                                          onChanged: (v) {
                                            setState(() {
                                              mealChecked[key] = v!;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      // ======== SUMMARY BOX ========
                      const SizedBox(height: 20),

                      FormSectionCard(
                        icon: Icons.summarize_rounded,
                        color: Colors.green.shade400,
                        label: 'DA Summary',
                        child: Column(
                          children: [
                            // Total Days
                            Container(
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.amber.shade50,
                                    Colors.amber.shade100.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.amber.shade200,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade200,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.wb_sunny_rounded,
                                          size: 20,
                                          color: Colors.amber.shade900,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        "Total Days Selected:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade600,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.amber.shade300,
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      "${dayChecked.values.where((v) => v).length}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Total Nights
                            Container(
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.indigo.shade50,
                                    Colors.indigo.shade100.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.indigo.shade200,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.shade200,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.nightlight_round,
                                          size: 20,
                                          color: Colors.indigo.shade900,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        "Total Nights Selected:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.shade600,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.indigo.shade300,
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      "${nightChecked.values.where((v) => v).length}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Total DA
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green.shade400,
                                    Colors.green.shade600,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.shade300,
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_wallet_rounded,
                                          size: 24,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        "Total DA:",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      "₹ ${_getSummaryDA()}",
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (!isNA) ...[
                        const SizedBox(height: 20),

                        FormSectionCard(
                          icon: Icons.receipt_rounded,
                          color: Colors.orange.shade400,
                          label: 'Remarks',
                          child: CustomTextFormField(
                            hintText: 'Enter Remarks...',
                            maxlines: 3,
                            textController: controller.remarksController,
                            accentColor: Colors.orange.shade400,
                          ),
                        ),
                      ],
                    ],

                    if (showLocationFields) ...[
                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.place_rounded,
                        color: Colors.blue.shade400,
                        label: 'Place of visit',
                        child: CustomTextFormField(
                          hintText: 'Enter Place of Visit',
                          textController: controller.placeVisitController,
                          accentColor: Colors.blue.shade400,
                        ),
                      ),

                      const SizedBox(height: 16),

                      FormSectionCard(
                        isRequired: true,
                        icon: Icons.description_rounded,
                        color: Colors.cyan.shade500,
                        label: 'Purpose of visit',
                        child: CustomTextFormField(
                          hintText: 'Enter Purpose of Visit',
                          textController: controller.purposeVisitController,
                          accentColor: Colors.cyan.shade500,
                        ),
                      ),

                      const SizedBox(height: 16),

                      FormSectionCard(
                        icon: Icons.note_alt_rounded,
                        color: Colors.orange.shade400,
                        label: 'Remarks',
                        child: CustomTextFormField(
                          hintText: 'Enter Remarks...',
                          textController: controller.remarksController,
                          accentColor: Colors.orange.shade400,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: SubmitButton(
                        title: "Submit Daily Allowance",
                        color: AppColors.primary,
                        isLoading: isSubmitting,
                        onPressed: () async {
                          if (isSubmitting) return;

                          // START LOADING
                          setState(() => isSubmitting = true);

                          // -----------------------------
                          // VALIDATION FUNCTION
                          // -----------------------------
                          String? validateDAForm() {
                            if (controller.selectedTourType == null ||
                                controller.selectedTourType!.isEmpty) {
                              return "Please select Tour Type";
                            }

                            if (controller.selectedTourId == null ||
                                controller.selectedTourId!.isEmpty) {
                              return "Please select Tour ID";
                            }

                            if (isNA) {
                              if (controller.selectedState == null ||
                                  controller.selectedState!.isEmpty) {
                                return "Please select State";
                              }

                              if (controller.selectedDistrict == null ||
                                  controller.selectedDistrict!.isEmpty) {
                                return "Please select City";
                              }
                            }

                            if (dateRange.isEmpty) {
                              return "Please select From and To dates";
                            }

                            if (totalDaysSelected + totalNightsSelected == 0) {
                              return "Please select at least one Day or Night";
                            }

                            if (isNA) {
                              if (controller
                                  .placeVisitController
                                  .text
                                  .isEmpty) {
                                return "Place of Visit is required";
                              }

                              if (controller
                                  .purposeVisitController
                                  .text
                                  .isEmpty) {
                                return "Purpose of Visit is required";
                              }
                            }

                            return null;
                          }

                          // RUN VALIDATION
                          final error = validateDAForm();
                          if (error != null) {
                            customSnackbarPremium("Error", error, "error");
                            setState(() => isSubmitting = false);
                            return;
                          }

                          // ----------------------------------------
                          // BUILD JSON FOR DAY/NIGHT
                          // ----------------------------------------
                          List<Map<String, dynamic>> buildDateSelectionJson() {
                            return dateRange.map((date) {
                              final key =
                                  "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

                              return {
                                "date":
                                    "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",

                                // -------------------------
                                // MAIN VALUE (1 if any DA)
                                // -------------------------
                                "value":
                                    (dayChecked[key] == true ||
                                            nightChecked[key] == true)
                                        ? 1
                                        : 0,

                                // -------------------------
                                // Detailed Flags
                                // -------------------------
                                "day": dayChecked[key] ?? false,
                                "night": nightChecked[key] ?? false,
                                "meal": mealChecked[key] ?? false,

                                // -------------------------
                                // 1/0 numeric format
                                // -------------------------
                                "meal_value": mealChecked[key] == true ? 1 : 0,
                              };
                            }).toList();
                          }

                          final selectedDateJson = buildDateSelectionJson();

                          // ----------------------------------------
                          // FINAL DAYS & NIGHTS
                          // ----------------------------------------
                          final String finalNoDays =
                              totalDaysSelected.toString();
                          final String finalNoNights =
                              totalNightsSelected.toString();
                          final String finalAmount = _getSummaryDA().toString();

                          print("===== DAILY ALLOWANCE SUBMIT DATA =====");
                          print(
                            "Tour Type        : ${controller.selectedTourTypeValue}",
                          );
                          print(
                            "State            : ${controller.selectedState}",
                          );
                          print(
                            "District         : ${controller.selectedDistrict}",
                          );
                          print(
                            "Block            : ${controller.selectedBlock}",
                          );
                          print(
                            "From Date        : ${DateFormatterHelper.formatToYMD(controller.fromDateController.text)}",
                          );
                          print(
                            "To Date          : ${DateFormatterHelper.formatToYMD(controller.toDateController.text)}",
                          );
                          print("DA Amount        : $finalAmount");
                          print(
                            "Place            : ${controller.placeVisitController.text}",
                          );
                          print(
                            "Purpose          : ${controller.purposeVisitController.text}",
                          );
                          print(
                            "Tour ID          : ${controller.selectedTourId}",
                          );
                          print("User ID          : ${userData?['emp_id']}");
                          print(
                            "Remarks          : ${controller.remarksController.text}",
                          );
                          print("No. of Days      : $finalNoDays");
                          print("No. of Nights    : $finalNoNights");
                          print("Date Selection JSON:");
                          print(selectedDateJson);
                          print("========================================");

                          // ----------------------------------------
                          // API CALL
                          // ----------------------------------------
                          final response = await ApiHelper().insertDailyAllowance(
                            tourType: controller.selectedTourTypeValue ?? "NA",
                            isMeal:
                                "0", // meals are sent per date in dayNightJson
                            stateName: controller.selectedState ?? "NA",
                            distName: controller.selectedDistrict ?? "NA",
                            blockName: controller.selectedBlock ?? "NA",

                            dateFrom: DateFormatterHelper.formatToYMD(
                              controller.fromDateController.text,
                            ),
                            dateTo: DateFormatterHelper.formatToYMD(
                              controller.toDateController.text,
                            ),

                            amount: finalAmount,
                            place: controller.placeVisitController.text,
                            purpose: controller.purposeVisitController.text,

                            tourId: controller.selectedTourId ?? "NA",
                            userId: userData?['emp_id'].toString() ?? "NA",

                            remarks: controller.remarksController.text,
                            noDays: finalNoDays,
                            noNights: finalNoNights,
                            dayNightJson: selectedDateJson,
                          );

                          // STOP LOADING
                          setState(() => isSubmitting = false);

                          // ----------------------------------------
                          // HANDLE API RESPONSE
                          // ----------------------------------------
                          if (response == null) {
                            customSnackbarPremium(
                              "Error",
                              "Something went wrong. Please try again.",
                              "error",
                            );
                            return;
                          }

                          if (response["status"] == 1) {
                            customSnackbarPremium(
                              "Success",
                              response["message"] ??
                                  "Daily Allowance Submitted",
                              "success",
                            );

                            clearAllDAFields();
                            Get.offAll(() => HomePage());
                          } else {
                            customSnackbarPremium(
                              "Failed",
                              response["message"] ?? "Submission failed",
                              "error",
                            );
                          }
                        },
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
