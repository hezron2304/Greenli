class WeatherModel {
  final String cityName;
  final double temp;
  final String description;
  final double humidity;
  final double uvIndex;
  final double pm25;
  final String iconCode;

  WeatherModel({
    required this.cityName,
    required this.temp,
    required this.description,
    required this.humidity,
    required this.uvIndex,
    required this.pm25,
    required this.iconCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // Safety for nodes
    final locationNode = json['location'] as Map<String, dynamic>? ?? {};
    final currentNode = json['current'] as Map<String, dynamic>? ?? {};
    final conditionNode = currentNode['condition'] as Map<String, dynamic>? ?? {};
    final airQualityNode = currentNode['air_quality'] as Map<String, dynamic>? ?? {};

    // 2. UPDATED WEATHER MODEL: Map JSON safely and use .toDouble() for numerals
    return WeatherModel(
      cityName: locationNode['name']?.toString() ?? 'Unknown City',
      temp: (currentNode['temp_c'] as num?)?.toDouble() ?? 0.0,
      description: conditionNode['text']?.toString() ?? 'Unknown',
      humidity: (currentNode['humidity'] as num?)?.toDouble() ?? 0.0,
      uvIndex: (currentNode['uv'] as num?)?.toDouble() ?? 0.0,
      pm25: (airQualityNode['pm2_5'] as num?)?.toDouble() ?? 0.0,
      iconCode: conditionNode['icon']?.toString() ?? '',
    );
  }
}
