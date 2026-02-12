import 'dart:math';
import 'package:weather__charge/data/models/weather_data.dart';

class WeatherService {
  static final Random _random = Random();

  static Future<WeatherData> getCurrentWeather() async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    // Generate mock weather data
    final temperature = 15 + _random.nextDouble() * 20; // 15-35°C
    final conditions = WeatherCondition.values;
    final condition = conditions[_random.nextInt(conditions.length)];
    final humidity = 30 + _random.nextDouble() * 40; // 30-70%
    final windSpeed = _random.nextDouble() * 15; // 0-15 km/h

    return WeatherData(
      temperature: temperature,
      condition: condition,
      humidity: humidity,
      windSpeed: windSpeed,
      description: _getWeatherDescription(condition, temperature),
      clothingSuggestion: _getClothingSuggestion(condition, temperature),
      lastUpdated: DateTime.now(),
    );
  }

  static String _getWeatherDescription(WeatherCondition condition, double temperature) {
    switch (condition) {
      case WeatherCondition.sunny:
        return temperature > 25 ? 'Hot and sunny' : 'Bright and sunny';
      case WeatherCondition.cloudy:
        return 'Overcast with clouds';
      case WeatherCondition.rainy:
        return temperature > 20 ? 'Warm rain showers' : 'Cool and rainy';
      case WeatherCondition.snowy:
        return 'Snow falling';
      case WeatherCondition.windy:
        return 'Strong winds';
      case WeatherCondition.thunderstorm:
        return 'Thunderstorms expected';
    }
  }

  static String _getClothingSuggestion(WeatherCondition condition, double temperature) {
    if (temperature < 10) {
      return 'Wear a heavy coat, scarf, and warm layers';
    } else if (temperature < 20) {
      switch (condition) {
        case WeatherCondition.rainy:
          return 'Light jacket and umbrella recommended';
        case WeatherCondition.windy:
          return 'Windbreaker or light jacket';
        case WeatherCondition.snowy:
          return 'Warm coat and waterproof boots';
        default:
          return 'Light sweater or jacket';
      }
    } else if (temperature < 30) {
      switch (condition) {
        case WeatherCondition.rainy:
          return 'Light clothing with umbrella';
        case WeatherCondition.sunny:
          return 'Comfortable clothing and sunglasses';
        case WeatherCondition.thunderstorm:
          return 'Stay indoors if possible';
        default:
          return 'Comfortable casual wear';
      }
    } else {
      return 'Light, breathable clothing and stay hydrated';
    }
  }

  static String getWeatherIcon(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
        return '☀️';
      case WeatherCondition.cloudy:
        return '☁️';
      case WeatherCondition.rainy:
        return '🌧️';
      case WeatherCondition.snowy:
        return '❄️';
      case WeatherCondition.windy:
        return '💨';
      case WeatherCondition.thunderstorm:
        return '⛈️';
    }
  }
}