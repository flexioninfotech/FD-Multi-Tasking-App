import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:weather__charge/data/models/weather_data.dart';
import 'package:weather__charge/data/services/weather_service.dart';
import 'package:weather__charge/data/services/storage_service.dart';
import 'package:weather__charge/data/services/notification_service.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  Timer? _timer;

  WeatherBloc() : super(WeatherInitial()) {
    on<WeatherRequested>(_onWeatherRequested);
    on<WeatherRefreshed>(_onWeatherRefreshed);
    on<WeatherNotificationScheduled>(_onWeatherNotificationScheduled);
    
    add(const WeatherRequested());
    _scheduleDailyWeatherNotification();
  }

  void _onWeatherRequested(WeatherRequested event, Emitter<WeatherState> emit) async {
    emit(WeatherLoading());
    
    try {
      // Try to load cached weather data first
      final cachedWeather = StorageService.loadWeatherData();
      if (cachedWeather != null && 
          DateTime.now().difference(cachedWeather.lastUpdated).inHours < 2) {
        emit(WeatherLoaded(cachedWeather));
        return;
      }

      // Fetch fresh weather data
      final weatherData = await WeatherService.getCurrentWeather();
      await StorageService.saveWeatherData(weatherData);
      emit(WeatherLoaded(weatherData));
    } catch (e) {
      emit(WeatherError('Failed to fetch weather data: \$e'));
    }
  }

  void _onWeatherRefreshed(WeatherRefreshed event, Emitter<WeatherState> emit) async {
    if (state is WeatherLoaded) {
      emit(WeatherRefreshing((state as WeatherLoaded).weatherData));
    }
    
    try {
      final weatherData = await WeatherService.getCurrentWeather();
      await StorageService.saveWeatherData(weatherData);
      emit(WeatherLoaded(weatherData));
    } catch (e) {
      if (state is WeatherRefreshing) {
        emit(WeatherLoaded((state as WeatherRefreshing).weatherData));
      } else {
        emit(WeatherError('Failed to refresh weather data: \$e'));
      }
    }
  }

  void _onWeatherNotificationScheduled(WeatherNotificationScheduled event, Emitter<WeatherState> emit) async {
    if (state is WeatherLoaded) {
      final weather = (state as WeatherLoaded).weatherData;
      await NotificationService.showWeatherNotification(
        title: 'Good Morning! ☀️',
        message: '${weather.temperature.round()}° ${weather.description}\n${weather.clothingSuggestion}',
      );
    }
  }

  void _scheduleDailyWeatherNotification() {
    _timer?.cancel();
    
    // Schedule notification for 8 AM every day
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, 8, 0);
    
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }
    
    _timer = Timer.periodic(const Duration(hours: 24), (timer) {
      add(const WeatherNotificationScheduled());
    });

    // Initial timer for first notification
    Timer(scheduledTime.difference(now), () {
      add(const WeatherNotificationScheduled());
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}