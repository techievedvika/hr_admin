import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class JsonFileDownloader {
  /// Saves a JSON object into a file with optional images
  /// [jsonObject] : Your JSON data as a Map
  /// [uniqueId] : A unique string (timestamp, ID, etc.) for filename
  /// [formName] : Static name prefix for the file (example: "cab_meter_tracing_form")
  /// [imageFiles] : Optional list of image files (names auto-generated from original path)
  Future<String?> downloadJsonFile({
    required Map<String, dynamic> jsonObject,
    required String uniqueId,
    required String formName,
    List<File>? imageFiles,
  }) async {
    Directory? targetDirectory;

    if (Platform.isAndroid) {
      targetDirectory = await _getAndroidDirectory();
    } else if (Platform.isIOS) {
      targetDirectory = await getApplicationDocumentsDirectory();
    } else {
      targetDirectory = await getDownloadsDirectory();
    }

    if (targetDirectory != null) {
      // Prepare file path
      String filePath = '${targetDirectory.path}/${formName}_$uniqueId.txt';
      File file = File(filePath);

      // ✅ Convert images with their original file names
      if (imageFiles != null && imageFiles.isNotEmpty) {
        Map<String, String> imagesWithNames = {};
        for (var image in imageFiles) {
          List<int> imageBytes = await image.readAsBytes();
          String base64Image = base64Encode(imageBytes);

          // Extract filename from path
          String fileName = image.path.split('/').last;
          imagesWithNames[fileName] = base64Image;
        }
        jsonObject['images'] = imagesWithNames;
      }

      // ✅ Write JSON into file
      await file.writeAsString(jsonEncode(jsonObject));

      return filePath;
    } else {
      throw Exception('Could not find a valid directory to save the file.');
    }
  }

  // ✅ Helper for Android Scoped Storage
  Future<Directory?> _getAndroidDirectory() async {
    if (Platform.isAndroid) {
      var androidInfo = await DeviceInfoPlugin().androidInfo;

      if (androidInfo.version.sdkInt >= 30) {
        if (await Permission.manageExternalStorage.isGranted) {
          return Directory('/storage/emulated/0/Download');
        } else {
          await Permission.manageExternalStorage.request();
          return Directory('/storage/emulated/0/Download');
        }
      } else {
        if (await Permission.storage.isGranted) {
          return Directory('/storage/emulated/0/Download');
        } else {
          await Permission.storage.request();
          return Directory('/storage/emulated/0/Download');
        }
      }
    }
    return null;
  }
}
