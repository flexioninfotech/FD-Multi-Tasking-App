part of 'weather_bloc.dart';

abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object> get props => [];
}

class WeatherRequested extends WeatherEvent {
  const WeatherRequested();
}

class WeatherRefreshed extends WeatherEvent {
  const WeatherRefreshed();
}

class WeatherNotificationScheduled extends WeatherEvent {
  const WeatherNotificationScheduled();
}