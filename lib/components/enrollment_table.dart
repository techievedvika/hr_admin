import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EnrollmentTable<T> extends StatelessWidget {
  final T controller;

  // Accessors to get data from the controller
  final List<String> Function(T) getGrades;
  final List<TextEditingController> Function(T) getBoysControllers;
  final List<TextEditingController> Function(T) getGirlsControllers;
  final List<FocusNode> Function(T) getBoysFocusNodes;
  final List<FocusNode> Function(T) getGirlsFocusNodes;
  final List<int> Function(T) getTotals;
  final int Function(T) getGrandTotalBoys;
  final int Function(T) getGrandTotalGirls;
  final int Function(T) getGrandTotal;
  final void Function(T) updateTotals;
  final String? Function(T)? getTableError; // made optional

  const EnrollmentTable({
    super.key,
    required this.controller,
    required this.getGrades,
    required this.getBoysControllers,
    required this.getGirlsControllers,
    required this.getBoysFocusNodes,
    required this.getGirlsFocusNodes,
    required this.getTotals,
    required this.getGrandTotalBoys,
    required this.getGrandTotalGirls,
    required this.updateTotals,
    this.getTableError, // optional now
    required this.getGrandTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Table(
            border: TableBorder.all(color: Colors.grey),
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
              3: FlexColumnWidth(1),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              // Header
              const TableRow(
                children: [
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(10.0),
                      child: Text(
                        "Grade",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      "Boys",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Center(
                    child: Text(
                      "Girls",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Center(
                    child: Text(
                      "Total",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              // Grade Rows
              ...getGrades(controller).map((grade) {
                int index = getGrades(controller).indexOf(grade);
                return TableRow(
                  children: [
                    Center(child: Text(grade)),
                    Center(
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        controller: getBoysControllers(controller)[index],
                        textAlign: TextAlign.center,
                        focusNode: getBoysFocusNodes(controller)[index],
                        onTap: () {
                          if (getBoysControllers(controller)[index].text == "0") {
                            getBoysControllers(controller)[index].clear();
                          }
                        },
                        onChanged: (_) => updateTotals(controller),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 4,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        controller: getGirlsControllers(controller)[index],
                        textAlign: TextAlign.center,
                        focusNode: getGirlsFocusNodes(controller)[index],
                        onTap: () {
                          if (getGirlsControllers(controller)[index].text == "0") {
                            getGirlsControllers(controller)[index].clear();
                          }
                        },
                        onChanged: (_) => updateTotals(controller),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 4,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        "${getTotals(controller)[index]}",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                );
              }).toList(),

              // Grand Total Row
              TableRow(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text(
                        "Grand Total",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      "${getGrandTotalBoys(controller)}",
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Center(
                    child: Text(
                      "${getGrandTotalGirls(controller)}",
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Center(
                    child: Text(
                      "${getGrandTotal(controller)}",
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Error Message (only if getTableError is provided)
          if (getTableError != null)
            Obx(
                  () {
                final error = getTableError!(controller);
                return (error == null || error.isEmpty)
                    ? const SizedBox.shrink()
                    : Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    error,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
