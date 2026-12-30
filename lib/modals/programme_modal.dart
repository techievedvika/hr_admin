class ProgramModel {
  final int id;
  final String program;
  final String status;

  ProgramModel({
    required this.id,
    required this.program,
    required this.status,
  });

  factory ProgramModel.fromJson(Map<String, dynamic> json) {
    return ProgramModel(
      id: json['program_id'] ?? 0,
      program: json['program'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
