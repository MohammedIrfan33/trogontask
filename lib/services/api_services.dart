import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:trogontask/model/video_item.dart';

class ApiService {
  static const String baseUrl = 'https://trogon.info/task/api/';

  Future<VideosModel> fetchVideoDetails() async {
    final url = Uri.parse('${baseUrl}video_details.php?user_id=9');

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return VideosModel.fromJson(jsonData['data']);
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('No Internet Connection');
    } on TimeoutException {
      throw Exception('Request Timeout');
    } catch (_) {
      throw Exception('Something went wrong');
    }
  }

  Future<bool> saveVideoProgress({
    required int userId,
    required int videoId,
    required int totalDuration,
    required int userProgress,
  }) async {
    final url = Uri.parse(
      '${baseUrl}/save_progress.php?user_id= 9 &video_id=$videoId&total_duration=$totalDuration&user_progress=$userProgress',
    );

    try {
      final response = await http
          .get(
            url,
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return jsonData['status'] == 1;
      } else {
        return false;
      }
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
