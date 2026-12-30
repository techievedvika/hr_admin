// To parse this JSON data:
//
//     final employeeTasks = employeeTasksFromJson(jsonString);

import 'dart:convert';

EmployeeTasksResponse employeeTasksFromJson(String str) =>
    EmployeeTasksResponse.fromJson(json.decode(str));

String employeeTasksToJson(EmployeeTasksResponse data) =>
    json.encode(data.toJson());

class EmployeeTasksResponse {
  int? status;
  String? message;
  List<EmployeeTask>? data;

  EmployeeTasksResponse({
    this.status,
    this.message,
    this.data,
  });

  factory EmployeeTasksResponse.fromJson(Map<String, dynamic> json) =>
      EmployeeTasksResponse(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<EmployeeTask>.from(
            json["data"].map((x) => EmployeeTask.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class EmployeeTask {
  String? formName;

  EmployeeTask({
    this.formName,
  });

  factory EmployeeTask.fromJson(Map<String, dynamic> json) => EmployeeTask(
    formName: json["form_name"],
  );

  Map<String, dynamic> toJson() => {
    "form_name": formName,
  };
}
