import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FileUploadService {
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  /// Pick a CV file (PDF, DOC, DOCX)
  static Future<PlatformFile?> pickCVFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files.first;
      }
      return null;
    } catch (e) {
      debugPrint('Error picking file: $e');
      return null;
    }
  }

  /// Upload CV file to backend
  static Future<Map<String, dynamic>?> uploadCV({
    required PlatformFile file,
    int? applicationId,
    String? platform,
    String? notes,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/cv/upload'),
      );

      // Add file
      if (kIsWeb) {
        // For web, use bytes
        request.files.add(http.MultipartFile.fromBytes(
          'cv_file',
          file.bytes!,
          filename: file.name,
        ));
      } else {
        // For mobile, use file path
        request.files.add(await http.MultipartFile.fromPath(
          'cv_file',
          file.path!,
          filename: file.name,
        ));
      }

      // Add metadata
      if (applicationId != null) {
        request.fields['application_id'] = applicationId.toString();
      }
      if (platform != null) {
        request.fields['platform'] = platform;
      }
      if (notes != null) {
        request.fields['notes'] = notes;
      }

      // Send request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(responseData);
      } else {
        debugPrint('Upload failed: ${response.statusCode}');
        debugPrint('Response: $responseData');
        return null;
      }
    } catch (e) {
      debugPrint('Error uploading CV: $e');
      return null;
    }
  }

  /// Get list of uploaded CVs
  static Future<List<Map<String, dynamic>>> getUploadedCVs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cv/list'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching CVs: $e');
      return [];
    }
  }

  /// Download CV file
  static Future<bool> downloadCV(String cvId, String filename) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cv/download/$cvId'),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        // Save file logic here (different for web and mobile)
        debugPrint('CV downloaded successfully');
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error downloading CV: $e');
      return false;
    }
  }

  /// Delete uploaded CV
  static Future<bool> deleteCV(String cvId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cv/delete/$cvId'),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting CV: $e');
      return false;
    }
  }

  /// Get file size in human-readable format
  static String getFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Validate file size (max 10MB)
  static bool isFileSizeValid(int bytes) {
    const maxSize = 10 * 1024 * 1024; // 10MB
    return bytes <= maxSize;
  }
}
