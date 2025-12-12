class WeatherModel {
  final String cityName;
  final double temperature;
  final String description;
  final int weatherId; // ID untuk logika prediksi panen

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.weatherId,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'],
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'],
      weatherId: json['weather'][0]['id'],
    );
  }
}