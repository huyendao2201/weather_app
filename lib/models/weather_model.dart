class Weather {
  final String cityName;
  final double temperature;
  final int humidity;
  final String description;
  final String iconCode;
  final double feelsLike;
  final double windSpeed;
  final int pressure;
  final String country;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.humidity,
    required this.description,
    required this.iconCode,
    required this.feelsLike,
    required this.windSpeed,
    required this.pressure,
    required this.country,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temperature: json['main']['temp'].toDouble(),
      humidity: json['main']['humidity'],
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      feelsLike: json['main']['feels_like'].toDouble(),
      windSpeed: json['wind']['speed'].toDouble(),
      pressure: json['main']['pressure'],
      country: json['sys']['country'] ?? '',
    );
  }

  /// Lấy URL icon thời tiết từ OpenWeatherMap
  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';
}
