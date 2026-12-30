class EmployeeDA {
  final int empDa;

  EmployeeDA({required this.empDa});

  factory EmployeeDA.fromJson(Map<String, dynamic> json) {
    return EmployeeDA(empDa: json['data']['emp_da']);
  }

  Map<String, dynamic> toJson() {
    return {'emp_da': empDa};
  }
}
