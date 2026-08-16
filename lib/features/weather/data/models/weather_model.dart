class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final String description;
  final int humidity;
  final double windSpeed;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    this.feelsLike = 0,
    this.tempMin = 0,
    this.tempMax = 0,
    required this.description,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    return WeatherModel(
      cityName:    json['name'],
      temperature: (main['temp'] as num).toDouble(),
      feelsLike:   (main['feels_like'] as num?)?.toDouble() ?? 0,
      tempMin:     (main['temp_min'] as num?)?.toDouble() ?? 0,
      tempMax:     (main['temp_max'] as num?)?.toDouble() ?? 0,
      description: json['weather'][0]['description'],
      humidity:    (main['humidity'] as num).toInt(),
      windSpeed:   (json['wind']['speed'] as num).toDouble(),
    );
  }
}
