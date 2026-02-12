part of 'battery_bloc.dart';

abstract class BatteryEvent extends Equatable {
  const BatteryEvent();

  @override
  List<Object> get props => [];
}

class BatteryInitialized extends BatteryEvent {
  const BatteryInitialized();
}

class BatterySettingsUpdated extends BatteryEvent {
  final BatterySettings settings;

  const BatterySettingsUpdated(this.settings);

  @override
  List<Object> get props => [settings];
}

class BatteryLevelUpdated extends BatteryEvent {
  final int batteryLevel;
  final bool isCharging;

  const BatteryLevelUpdated({
    required this.batteryLevel,
    required this.isCharging,
  });

  @override
  List<Object> get props => [batteryLevel, isCharging];
}