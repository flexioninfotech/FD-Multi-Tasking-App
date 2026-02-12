import 'package:equatable/equatable.dart';

enum WeatherCondition {
  sunny,
  cloudy,
  rainy,
  snowy,
  windy,
  thunderstorm,
}

class WeatherData extends Equatable {
  final double temperature;
  final WeatherCondition condition;
  final double humidity;
  final double windSpeed;
  final String description;
  final String clothingSuggestion;
  final DateTime lastUpdated;

  const WeatherData({
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.clothingSuggestion,
    required this.lastUpdated,
  });

  WeatherData copyWith({
    double? temperature,
    WeatherCondition? condition,
    double? humidity,
    double? windSpeed,
    String? description,
    String? clothingSuggestion,
    DateTime? lastUpdated,
  }) => WeatherData(
        temperature: temperature ?? this.temperature,
        condition: condition ?? this.condition,
        humidity: humidity ?? this.humidity,
        windSpeed: windSpeed ?? this.windSpeed,
        description: description ?? this.description,
        clothingSuggestion: clothingSuggestion ?? this.clothingSuggestion,
        lastUpdated: lastUpdated ?? this.lastUpdated,
      );

  Map<String, dynamic> toJson() => {
        'temperature': temperature,
        'condition': condition.name,
        'humidity': humidity,
        'windSpeed': windSpeed,
        'description': description,
        'clothingSuggestion': clothingSuggestion,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory WeatherData.fromJson(Map<String, dynamic> json) => WeatherData(
        temperature: json['temperature'].toDouble(),
        condition: WeatherCondition.values.firstWhere(
          (e) => e.name == json['condition'],
          orElse: () => WeatherCondition.sunny,
        ),
        humidity: json['humidity'].toDouble(),
        windSpeed: json['windSpeed'].toDouble(),
        description: json['description'],
        clothingSuggestion: json['clothingSuggestion'],
        lastUpdated: DateTime.parse(json['lastUpdated']),
      );

  @override
  List<Object?> get props => [temperature, condition, humidity, windSpeed, description, clothingSuggestion, lastUpdated];
}