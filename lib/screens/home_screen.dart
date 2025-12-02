import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  
  // Sử dụng Future để dùng với FutureBuilder
  Future<Weather>? _weatherFuture;
  String? _errorMessage;
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Tải thành phố cuối cùng đã tìm kiếm từ SharedPreferences
  Future<void> _loadLastCity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastCity = prefs.getString('lastCity');
      if (lastCity != null && lastCity.isNotEmpty) {
        _controller.text = lastCity;
        _fetchWeather(lastCity);
      }
    } catch (e) {
      debugPrint('Lỗi khi tải thành phố: $e');
    } finally {
      setState(() => _isInitialLoad = false);
    }
  }

  /// Lưu thành phố vào SharedPreferences
  Future<void> _saveLastCity(String city) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastCity', city);
    } catch (e) {
      debugPrint('Lỗi khi lưu thành phố: $e');
    }
  }

  /// Gọi API để lấy thông tin thời tiết
  void _fetchWeather(String city) {
    if (city.trim().isEmpty) {
      _showErrorDialog('Vui lòng nhập tên thành phố!');
      return;
    }

    setState(() {
      _errorMessage = null;
      _weatherFuture = _weatherService.fetchWeather(city).then((weather) {
        _saveLastCity(city);
        return weather;
      }).catchError((error) {
        setState(() => _errorMessage = error.toString());
        throw error;
      });
    });
  }

  /// Hiển thị dialog lỗi
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Text('Lỗi'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade400,
              Colors.blue.shade800,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Header
                const Text(
                  '🌤️ Tin tức Thời tiết',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Search Box
                _buildSearchBox(),
                
                const SizedBox(height: 20),
                
                // Weather Content
                Expanded(
                  child: _isInitialLoad
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : _buildWeatherContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Widget ô tìm kiếm
  Widget _buildSearchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Nhập tên thành phố (VD: Hanoi, Tokyo...)',
                border: InputBorder.none,
                prefixIcon: Icon(Icons.search, color: Colors.blue),
              ),
              onSubmitted: _fetchWeather,
              textInputAction: TextInputAction.search,
            ),
          ),
          ElevatedButton(
            onPressed: () => _fetchWeather(_controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Tìm kiếm'),
          ),
        ],
      ),
    );
  }

  /// Widget hiển thị nội dung thời tiết sử dụng FutureBuilder
  Widget _buildWeatherContent() {
    if (_weatherFuture == null) {
      return _buildEmptyState();
    }

    return FutureBuilder<Weather>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        // Trạng thái đang tải
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Đang tải dữ liệu...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          );
        }

        // Trạng thái lỗi
        if (snapshot.hasError) {
          return _buildErrorState(_errorMessage ?? snapshot.error.toString());
        }

        // Trạng thái thành công
        if (snapshot.hasData) {
          return _buildWeatherCard(snapshot.data!);
        }

        return _buildEmptyState();
      },
    );
  }

  /// Widget trạng thái trống
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_queue,
            size: 100,
            color: Colors.white.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 16),
          Text(
            'Nhập tên thành phố để xem thời tiết',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  /// Widget trạng thái lỗi
  Widget _buildErrorState(String error) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _fetchWeather(_controller.text),
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget card hiển thị thông tin thời tiết
  Widget _buildWeatherCard(Weather weather) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Main Weather Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // City Name & Country
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 24),
                    const SizedBox(width: 4),
                    Text(
                      '${weather.cityName}, ${weather.country}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Weather Icon from API
                Image.network(
                  weather.iconUrl,
                  width: 120,
                  height: 120,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      _getWeatherIcon(weather.iconCode),
                      size: 80,
                      color: Colors.orange,
                    );
                  },
                ),

                // Temperature
                Text(
                  '${weather.temperature.toStringAsFixed(1)}°C',
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                // Description
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    weather.description.toUpperCase(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Feels Like
                Text(
                  'Cảm giác như: ${weather.feelsLike.toStringAsFixed(1)}°C',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Details Row
          Row(
            children: [
              Expanded(
                child: _buildDetailCard(
                  icon: Icons.water_drop,
                  iconColor: Colors.blue,
                  label: 'Độ ẩm',
                  value: '${weather.humidity}%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDetailCard(
                  icon: Icons.air,
                  iconColor: Colors.teal,
                  label: 'Gió',
                  value: '${weather.windSpeed} m/s',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDetailCard(
                  icon: Icons.speed,
                  iconColor: Colors.orange,
                  label: 'Áp suất',
                  value: '${weather.pressure} hPa',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget card chi tiết nhỏ
  Widget _buildDetailCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// Lấy icon thời tiết dựa trên mã icon
  IconData _getWeatherIcon(String iconCode) {
    switch (iconCode) {
      case '01d':
        return Icons.wb_sunny;
      case '01n':
        return Icons.nightlight_round;
      case '02d':
      case '02n':
        return Icons.cloud;
      case '03d':
      case '03n':
      case '04d':
      case '04n':
        return Icons.cloud_queue;
      case '09d':
      case '09n':
      case '10d':
      case '10n':
        return Icons.grain;
      case '11d':
      case '11n':
        return Icons.flash_on;
      case '13d':
      case '13n':
        return Icons.ac_unit;
      case '50d':
      case '50n':
        return Icons.blur_on;
      default:
        return Icons.wb_cloudy;
    }
  }
}
