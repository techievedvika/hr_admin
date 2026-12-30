class EmployeeModel {
  final int employeeId;
  final String employeeCode;
  final String firstName;
  final String middleName;
  final String lastName;
  final String dateOfBirth;
  final String gender;
  final String mobileNo;
  final String emailId;
  final String personalEmail;
  final String fatherName;
  final String fatherNumber;
  final String husbandName;
  final String location;
  final String maritialStatus;
  final String bloodGroup;
  final String aadharNo;
  final String pan;
  final String uanNumber;
  final String mothersName;
  final String mothersNumber;
  final String nomineeName;
  final String nomineeNumber;
  final String nomineeRelation;
  final String nomineeAddress1;
  final String nomineeAddress2;
  final String nomineeCity;
  final String nomineeState;
  final String nomineeCountry;
  final String nomineePin;
  final String bankAccountNo;
  final String bankBranchName;
  final String ifscCode;
  final String bankName;
  final String eduQualification;
  final String photograph;
  final String panImg;
  final String adhaarFront;
  final String adhaarBack;
  final String lastSalarySlip;
  final String experienceLetter;
  final String eduQualificationType;
  final String childName;
  final String eName1;
  final String eRelation1;
  final String eNumber1;
  final String eName2;
  final String eRelation2;
  final String eNumber2;
  final String permanentAddress1;
  final String permanentAddress2;
  final String permanentCity;
  final String permanentState;
  final String permanentCountry;
  final String permanentPincode;
  final String presentAddress1;
  final String presentAddress2;
  final String presentCity;
  final String presentState;
  final String presentCountry;
  final String presentPin;
  final String lastEmpName1;
  final String lastAddress1;
  final String lastDesignation1;
  final String lastFrom1;
  final String lastTo1;
  final String lastCtc1;
  final String lastEmpName2;
  final String lastAddress2;
  final String lastDesignation2;
  final String lastFrom2;
  final String lastTo2;
  final String lastCtc2;
  final String remark;
  final String createdAt;
  final String updatedAt;
  final String updatedBy;
  final String status;
  final String joiningDate;
  final String probationStatus;
  final String probationCompletedDate;
  final String exitDate;
  final String gpa;
  final String gmc;

  EmployeeModel({
    required this.employeeId,
    required this.employeeCode,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.dateOfBirth,
    required this.gender,
    required this.mobileNo,
    required this.emailId,
    required this.personalEmail,
    required this.fatherName,
    required this.fatherNumber,
    required this.husbandName,
    required this.location,
    required this.maritialStatus,
    required this.bloodGroup,
    required this.aadharNo,
    required this.pan,
    required this.uanNumber,
    required this.mothersName,
    required this.mothersNumber,
    required this.nomineeName,
    required this.nomineeNumber,
    required this.nomineeRelation,
    required this.nomineeAddress1,
    required this.nomineeAddress2,
    required this.nomineeCity,
    required this.nomineeState,
    required this.nomineeCountry,
    required this.nomineePin,
    required this.bankAccountNo,
    required this.bankBranchName,
    required this.ifscCode,
    required this.bankName,
    required this.eduQualification,
    required this.photograph,
    required this.panImg,
    required this.adhaarFront,
    required this.adhaarBack,
    required this.lastSalarySlip,
    required this.experienceLetter,
    required this.eduQualificationType,
    required this.childName,
    required this.eName1,
    required this.eRelation1,
    required this.eNumber1,
    required this.eName2,
    required this.eRelation2,
    required this.eNumber2,
    required this.permanentAddress1,
    required this.permanentAddress2,
    required this.permanentCity,
    required this.permanentState,
    required this.permanentCountry,
    required this.permanentPincode,
    required this.presentAddress1,
    required this.presentAddress2,
    required this.presentCity,
    required this.presentState,
    required this.presentCountry,
    required this.presentPin,
    required this.lastEmpName1,
    required this.lastAddress1,
    required this.lastDesignation1,
    required this.lastFrom1,
    required this.lastTo1,
    required this.lastCtc1,
    required this.lastEmpName2,
    required this.lastAddress2,
    required this.lastDesignation2,
    required this.lastFrom2,
    required this.lastTo2,
    required this.lastCtc2,
    required this.remark,
    required this.createdAt,
    required this.updatedAt,
    required this.updatedBy,
    required this.status,
    required this.joiningDate,
    required this.probationStatus,
    required this.probationCompletedDate,
    required this.exitDate,
    required this.gpa,
    required this.gmc,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      employeeId: json['employee_id'] ?? 0,
      employeeCode: json['employee_code'] ?? '',
      firstName: json['first_name'] ?? '',
      middleName: json['middle_name'] ?? '',
      lastName: json['last_name'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      gender: json['gender'] ?? '',
      mobileNo: json['mobile_no'] ?? '',
      emailId: json['email_id'] ?? '',
      personalEmail: json['personal_email'] ?? '',
      fatherName: json['father_name'] ?? '',
      fatherNumber: json['father_number'] ?? '',
      husbandName: json['husband_name'] ?? '',
      location: json['location'] ?? '',
      maritialStatus: json['maritial_status'] ?? '',
      bloodGroup: json['blood_group'] ?? '',
      aadharNo: json['aadhar_no'] ?? '',
      pan: json['pan'] ?? '',
      uanNumber: json['uan_number'] ?? '',
      mothersName: json['mothers_name'] ?? '',
      mothersNumber: json['mothers_number'] ?? '',
      nomineeName: json['nominee_name'] ?? '',
      nomineeNumber: json['nominee_number'] ?? '',
      nomineeRelation: json['nominee_relation'] ?? '',
      nomineeAddress1: json['nominee_address1'] ?? '',
      nomineeAddress2: json['nominee_address2'] ?? '',
      nomineeCity: json['nominee_city'] ?? '',
      nomineeState: json['nominee_state'] ?? '',
      nomineeCountry: json['nominee_country'] ?? '',
      nomineePin: json['nominee_pin'] ?? '',
      bankAccountNo: json['bank_account_no'] ?? '',
      bankBranchName: json['bank_branch_name'] ?? '',
      ifscCode: json['ifsc_code'] ?? '',
      bankName: json['bank_name'] ?? '',
      eduQualification: json['edu_qualification'] ?? '',
      photograph: json['photograph'] ?? '',
      panImg: json['pan_img'] ?? '',
      adhaarFront: json['adhaar_front'] ?? '',
      adhaarBack: json['adhaar_back'] ?? '',
      lastSalarySlip: json['last_salary_slip'] ?? '',
      experienceLetter: json['experience_letter'] ?? '',
      eduQualificationType: json['edu_qualification_type'] ?? '',
      childName: json['child_name'] ?? '',
      eName1: json['eName1'] ?? '',
      eRelation1: json['eRealtion1'] ?? '',
      eNumber1: json['eNumber1'] ?? '',
      eName2: json['eName2'] ?? '',
      eRelation2: json['eRealtion2'] ?? '',
      eNumber2: json['eNumber2'] ?? '',
      permanentAddress1: json['permanent_address1'] ?? '',
      permanentAddress2: json['permanent_address2'] ?? '',
      permanentCity: json['permanent_city'] ?? '',
      permanentState: json['permanent_state'] ?? '',
      permanentCountry: json['permanent_country'] ?? '',
      permanentPincode: json['permanent_pincode'] ?? '',
      presentAddress1: json['present_address1'] ?? '',
      presentAddress2: json['present_address2'] ?? '',
      presentCity: json['present_city'] ?? '',
      presentState: json['present_state'] ?? '',
      presentCountry: json['present_country'] ?? '',
      presentPin: json['present_pin'] ?? '',
      lastEmpName1: json['last_emp_name1'] ?? '',
      lastAddress1: json['last_address1'] ?? '',
      lastDesignation1: json['last_designation1'] ?? '',
      lastFrom1: json['last_from1'] ?? '',
      lastTo1: json['last_to1'] ?? '',
      lastCtc1: json['last_ctc1'] ?? '',
      lastEmpName2: json['last_emp_name2'] ?? '',
      lastAddress2: json['last_address2'] ?? '',
      lastDesignation2: json['last_designation2'] ?? '',
      lastFrom2: json['last_from2'] ?? '',
      lastTo2: json['last_to2'] ?? '',
      lastCtc2: json['last_ctc2'] ?? '',
      remark: json['remark'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      updatedBy: json['updated_by'] ?? '',
      status: json['status'] ?? '',
      joiningDate: json['joining_date'] ?? '',
      probationStatus: json['probation_status'] ?? '',
      probationCompletedDate: json['probation_completed_date'] ?? '',
      exitDate: json['exist_date'] ?? '',
      gpa: json['GPA'] ?? '',
      gmc: json['GMC'] ?? '',
    );
  }
}
