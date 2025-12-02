import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

/// Exception tùy chỉnh cho các lỗi thời tiết
class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);

  @override
  String toString() => message;
}

class WeatherService {
  // API Key từ OpenWeatherMap - Bạn cần đăng ký tại https://openweathermap.org/api
  final String apiKey = 'bf996e3aa75e37e15424fa7631e6df11';
  final String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  /// Lấy thông tin thời tiết theo tên thành phố
  /// Throws [WeatherException] nếu có lỗi
  Future<Weather> fetchWeather(String city) async {
    // Kiểm tra input
    if (city.trim().isEmpty) {
      throw WeatherException('Vui lòng nhập tên thành phố!');
    }

    final url = '$baseUrl?q=${Uri.encodeComponent(city.trim())}&appid=$apiKey&units=metric&lang=vi';

    try {
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw WeatherException('Kết nối quá chậm. Vui lòng thử lại!');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw WeatherException('Không tìm thấy thành phố "$city"!');
      } else if (response.statusCode == 401) {
        throw WeatherException('API Key không hợp lệ!');
      } else if (response.statusCode == 429) {
        throw WeatherException('Quá nhiều yêu cầu. Vui lòng thử lại sau!');
      } else {
        throw WeatherException('Lỗi máy chủ. Mã lỗi: ${response.statusCode}');
      }
    } on SocketException {
      throw WeatherException('Không có kết nối mạng. Vui lòng kiểm tra internet!');
    } on FormatException {
      throw WeatherException('Dữ liệu không hợp lệ từ máy chủ!');
    } on WeatherException {
      rethrow;
    } catch (e) {
      throw WeatherException('Đã xảy ra lỗi: ${e.toString()}');
    }
  }
}
