part of 'parking_bloc.dart';

abstract class ParkingEvent extends Equatable {
  const ParkingEvent();

  @override
  List<Object> get props => [];
}

class ParkingTimerStarted extends ParkingEvent {
  final String location;

  const ParkingTimerStarted({this.location = ''});

  @override
  List<Object> get props => [location];
}

class ParkingTimerStopped extends ParkingEvent {
  const ParkingTimerStopped();
}

class ParkingTimerUpdated extends ParkingEvent {
  final ParkingTimer timer;

  const ParkingTimerUpdated(this.timer);

  @override
  List<Object> get props => [timer];
}

class ParkingTimerTicked extends ParkingEvent {
  const ParkingTimerTicked();
}

class ParkingSettingsChanged extends ParkingEvent {
  final Duration duration;
  final bool reminderEnabled;
  final Duration reminderBefore;

  const ParkingSettingsChanged({
    required this.duration,
    required this.reminderEnabled,
    required this.reminderBefore,
  });

  @override
  List<Object> get props => [duration, reminderEnabled, reminderBefore];
}