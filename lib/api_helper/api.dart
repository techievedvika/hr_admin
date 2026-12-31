import 'dart:convert';
import 'dart:io'; // ✅ needed for SocketException
import 'package:http/http.dart' as http;
import 'package:online17000ft_new/modals/block_modal.dart';
import 'package:online17000ft_new/modals/city_modal.dart';
import 'package:online17000ft_new/modals/district_modal.dart';
import 'package:online17000ft_new/modals/emp_da_modal.dart';
import 'package:online17000ft_new/modals/payment_mode.dart';
import 'package:online17000ft_new/modals/payment_type_modal.dart';
import 'package:online17000ft_new/modals/profile_modal.dart';
import 'package:online17000ft_new/modals/state_modal.dart';
import 'package:online17000ft_new/modals/transport_mode.dart';
import 'package:online17000ft_new/modals/transport_reason.dart';
import '../homepage/employee_task.dart';
import '../modals/app_version.dart';
import '../modals/expense_head.dart';
import '../modals/programme_modal.dart';
import '../modals/staff_modal.dart';
import '../modals/stateDa_modal.dart';
import '../modals/tour_id_modal.dart';
import '../modals/tour_sunday_modal.dart';
import '../modals/vendor_modal.dart';

class ApiHelper {
  static const String baseUrl = "https://demo.17000ft.org/api/online";

  /// POST with form-data (for PHP $_POST)
  static Future<Map<String, dynamic>> login(Map<String, String> body) async {
    try {
      final url = Uri.parse("$baseUrl/login");

      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: body,
      );

      // Try to decode the response
      final decoded = jsonDecode(response.body);
      // Return decoded if it contains a 'message', otherwise fallback
      if (decoded is Map<String, dynamic> && decoded.containsKey('message')) {
        return decoded;
      }

      // fallback if API did not return a proper message
      return {
        "status": 0,
        "message":
            "Error: ${response.statusCode} - ${response.reasonPhrase ?? 'Unknown error'}",
      };
    } on SocketException catch (_) {
      // ✅ rethrow for no internet
      throw SocketException("No internet connection");
    } catch (e) {
      // other errors
      return {"status": 0, "message": "Exception: $e"};
    }
  }

  static Future<List<EmployeeTask>> employeeTask(int empId) async {
    final url = Uri.parse("$baseUrl/employee-tasks?empId=$empId");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      if (jsonData['status'] == 1) {
        return List<EmployeeTask>.from(
          jsonData['data'].map((x) => EmployeeTask.fromJson(x)),
        );
      } else {
        throw Exception(jsonData['message']);
      }
    } else {
      throw Exception("Failed to load employee tasks");
    }
  }

  static Future<List<NonBudgetedTour>> getNonBudgetedTours(int empId) async {
    final url = Uri.parse("$baseUrl/getNonBudgetedTours?emp_id=$empId");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => NonBudgetedTour.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format. Expected List.");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<NonBudgetedTour>> getDailyAllowance(int empId) async {
    final url = Uri.parse("$baseUrl/getNonBudgetedToursDA?emp_id=$empId");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      print(decoded);

      if (decoded is List) {
        return decoded.map((e) => NonBudgetedTour.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format. Expected List.");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<Vendor>> getVendors() async {
    final url = Uri.parse("$baseUrl/vendors");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => Vendor.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<ExpenseHead>> getExpenseHeads() async {
    final url = Uri.parse("$baseUrl/expense-head");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => ExpenseHead.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<ProgramModel>> getPrograms() async {
    final url = Uri.parse("$baseUrl/programme-master");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => ProgramModel.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<EmployeeModel>> getEmployees() async {
    final url = Uri.parse("$baseUrl/get-staff");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded["status"] == 1 && decoded["data"] is List) {
        return (decoded["data"] as List)
            .map((e) => EmployeeModel.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<PaymentTypeModal>> getPaymentType() async {
    final url = Uri.parse("$baseUrl/payment-type");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => PaymentTypeModal.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<PaymentModeModal>> getPaymentMode() async {
    final url = Uri.parse("$baseUrl/payment-mode");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => PaymentModeModal.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  Future<dynamic> insertExpense({
    required String office,
    required String tourId,
    required String vendorName,
    required String invoiceNo,
    required String dateOfInvoice,
    required String invoiceAmt,
    required String expenseDescription,
    required String expenseHead,
    required String program,
    required String expenseBy,
    List<File>? imageFiles,
    required String typeOfPayment,
    required String paymentDate,
    required String paidBy,
    required String paidAmt,
    String? modeOfPayment,
    String? refNo,
    String? chequeNo,
    int? uid,
  }) async {
    try {
      var uri = Uri.parse("$baseUrl/store-expense");

      var request = http.MultipartRequest("POST", uri);

      // Add regular fields
      request.fields.addAll({
        'office': office,
        'tour_id': tourId,
        'vendor_name': vendorName,
        'invoice_no': invoiceNo,
        'date_of_invoice': dateOfInvoice,
        'invoice_amt': invoiceAmt,
        'expense_desc': expenseDescription,
        'expense_head': expenseHead,
        'program': program,
        'expense_by': expenseBy,
        'type_of_payment': typeOfPayment,
        'payment_date': paymentDate,
        'paid_by': paidBy,
        'paid_amt': paidAmt,
        'mode_of_payment': modeOfPayment ?? "NA",
        'ref_no': refNo ?? "NA",
        'cheque_no': chequeNo ?? "NA",
        'uid': uid.toString(),
      });

      // Add image (if exists)
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (var file in imageFiles) {
          request.files.add(
            await http.MultipartFile.fromPath('image[]', file.path),
          );
        }
      } else {
        request.fields['image'] = 'NA';
      }

      // Send request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        print("❌ Error: ${response.statusCode}");
        print("Response: $responseData");
        return null;
      }
    } catch (e) {
      print("❌ Exception: $e");
      return null;
    }
  }

  Future<dynamic> insertExpenseClaim({
    required String date,
    required String expenseHead,
    required String amount,
    required String description,
    List<File>? imageFiles,
    required int uid,
  }) async {
    try {
      var uri = Uri.parse("$baseUrl/store-expense-claim");

      var request = http.MultipartRequest("POST", uri);
      request.headers['Accept'] = 'application/json';

      // Add regular fields
      request.fields.addAll({
        "date": date,
        "expense_head": expenseHead,
        "amount": amount,
        "description": description,
        "submitted_by": uid.toString(),
      });

      // Add image (if exists)
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (var file in imageFiles) {
          request.files.add(
            await http.MultipartFile.fromPath('image[]', file.path),
          );
        }
      } else {
        request.fields['image'] = 'NA';
      }

      // Send request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        print("❌ Error: ${response.statusCode}");
        print("Response: $responseData");
        return null;
      }
    } catch (e) {
      print("❌ Exception: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>> fetchRemainingLeaves(String empId) async {
    final url = Uri.parse('$baseUrl/get-leave-balance?emp_id=$empId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);

        return {'CL': (data['CL']), 'EL': (data['EL']), 'SL': (data['SL'])};
      } else {
        throw Exception('Failed to load leave data');
      }
    } catch (e) {
      print("Error fetching leave data: $e");
      rethrow;
    }
  }

  static Future<TourSundayModel?> fetchTourSundays(String empId) async {
    try {
      var url = Uri.parse("$baseUrl/get-tourSundays");

      print("EMP ID SENT: $empId");

      var response = await http.post(url, body: {"emp_id": empId});

      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        var body = jsonDecode(response.body);
        return TourSundayModel.fromJson(body);
      } else {
        print("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("API Error: $e");
      return null;
    }
  }

  Future<dynamic> insertLeaveRequest({
    required String half,
    required String leaveType,
    required String compOff,
    required String startDate,
    required String endDate,
    required String numberOfLeaves,
    required String message,
    List<File>? imageFiles,
    required int uid,
  }) async {
    try {
      var uri = Uri.parse("$baseUrl/leave-request");

      var request = http.MultipartRequest("POST", uri);
      request.headers['Accept'] = 'application/json';

      // Add regular fields
      request.fields.addAll({
        "half": half,
        "type": leaveType,
        "compoff": compOff,
        "start_date": startDate,
        "end_date": endDate,
        "Number_of_leaves": numberOfLeaves,
        "message": message,
        "emp_id": uid.toString(),
      });

      // Add image ONLY if it exists
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (var file in imageFiles) {
          request.files.add(
            await http.MultipartFile.fromPath('upload_prescription', file.path),
          );
        }
      }

      // IMPORTANT: Do NOT send any field for upload_prescription when empty!

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        print("❌ Error: ${response.statusCode}");
        print("Response: $responseData");
        return null;
      }
    } catch (e) {
      print("❌ Exception: $e");
      return null;
    }
  }

  // Fetch States
  Future<StateModal?> getStates() async {
    final url = Uri.parse("$baseUrl/get_state");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return StateModal.fromJson(jsonData);
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception in getStates: $e");
    }

    return null;
  }

  // Fetch City
  Future<CityModal?> getCity(String state) async {
    final url = Uri.parse("$baseUrl/get_district?state=$state");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return CityModal.fromJson(jsonData);
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception in getStates: $e");
    }

    return null;
  }

  // Fetch District
  Future<DistrictModal?> getDistrict(String state) async {
    final url = Uri.parse("$baseUrl/get_district?state=$state");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return DistrictModal.fromJson(jsonData);
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception in getStates: $e");
    }

    return null;
  }

  // Fetch Block
  Future<BlockModal?> getBlock(String district) async {
    final url = Uri.parse("$baseUrl/get_block?district=$district");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return BlockModal.fromJson(jsonData);
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception in getStates: $e");
    }

    return null;
  }

  // Fetch Emp DA
  Future<EmployeeDA?> getEmpDa(String empId) async {
    final url = Uri.parse("$baseUrl/get_empDA?emp_id=$empId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return EmployeeDA.fromJson(jsonData);
      } else {
        print("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception in getStates: $e");
    }

    return null;
  }

  // Fetch State DA
  Future<StateDaModal?> getStateDa(
      String empId,
      String state,
      String city,
      ) async {
    final url = Uri.parse('$baseUrl/get_stateDA').replace(
      queryParameters: {
        'emp_id': empId,
        'state': state,
        'city': city,
      },
    );

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic> || json['status'].toString() != '1') {
        return null;
      }
      return StateDaModal.fromJson(json);
    } catch (e) {
      print('Exception in getStateDa: $e');
      return null;
    }
  }
  Future<Map<String, dynamic>?> insertDailyAllowance({
    required String stateName,
    required String tourType,
    required String category,
    required String isMeal,
    required String distName,
    required String blockName,
    required String dateFrom,
    required String dateTo,
    required String amount,
    required String place,
    required String purpose,
    required String tourId,
    required String userId,
    required String remarks,
    required String noDays,
    required String noNights,
    required List<Map<String, dynamic>> dayNightJson,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/store-daily-allowance");

      final request = http.MultipartRequest("POST", uri);

      request.headers['Accept'] = 'application/json';

      // -------------------- FORM FIELDS --------------------

      request.fields.addAll({
        "tour_type": tourType,
        "category": category,
        "meals": isMeal,
        "state_name": stateName,
        "dist_name": distName,
        "block_name": blockName,
        "datefrom": dateFrom,
        "dateto": dateTo,
        "amount": amount,
        "place": place,
        "purpose": purpose,
        "tour_id": tourId,
        "userid": userId,
        "remarks": remarks,
        "no_days": noDays,
        "no_nights": noNights,
        "location": jsonEncode(dayNightJson),
      });

      // -------------------- API REQUEST --------------------

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(responseData);

        if (data is Map<String, dynamic>) {
          return data;
        }
      } else {
        print("Error: ${response.statusCode}");
        print("Response: $responseData");
      }

      return null;
    } catch (e) {
      print("Exception in insertDailyAllowance: $e");
      return null;
    }
  }
  Future<dynamic> insertTrf({
    required String travelDate,
    required String travelFrom,
    required String travelTo,
    required String modeOfTransport,
    required String reason,
    required String projectName,
    required String description,
    required String remark,
    required String uid,
  }) async {
    try {
      var uri = Uri.parse("$baseUrl/store-travel-requisition");

      var request = http.MultipartRequest("POST", uri);
      request.headers['Accept'] = 'application/json';

      // -------------------------
      // ADD FORM FIELDS
      // -------------------------
      request.fields.addAll({
        "travel_date": travelDate,
        "travel_from": travelFrom,
        "travel_to": travelTo,
        "mode": modeOfTransport,
        "reason": reason,
        "project_name": projectName,
        "description": description,
        "remark": remark,
        "submitted_by": uid,
      });

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        print("❌ Error: ${response.statusCode}");
        print("Response: $responseData");
        return null;
      }
    } catch (e) {
      print("❌ Exception: $e");
      return null;
    }
  }

  static Future<List<TransportModeModal>> getTransportMode() async {
    final url = Uri.parse("$baseUrl/transport-mode");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => TransportModeModal.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<List<TransportReasonModal>> getTransportReason() async {
    final url = Uri.parse("$baseUrl/transport-reason");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded.map((e) => TransportReasonModal.fromJson(e)).toList();
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<ProfileModal> getProfile(String empId) async {
    final url = Uri.parse("$baseUrl/profile?emp_id=$empId");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return ProfileModal.fromJson(decoded);
      } else {
        throw Exception("Unexpected API format");
      }
    } else {
      throw Exception("Failed with status ${response.statusCode}");
    }
  }

  static Future<AppVersion> getAppVersion() async {
    final url = Uri.parse("$baseUrl/get-version");

    try {
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          return AppVersion.fromJson(decoded);
        } else {
          throw Exception("Invalid response format: Expected JSON object");
        }
      } else {
        throw Exception("Request failed with status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching app version: $e");
    }
  }

  static Future<Map<String, dynamic>> updatePassword({
    required String userId,
    required String newPassword,
  }) async {
    final url = Uri.parse("$baseUrl/reset-password");

    final response = await http.post(
      url,
      body: {"user_id": userId, "password": newPassword},
    );

    return json.decode(response.body);
  }
}
