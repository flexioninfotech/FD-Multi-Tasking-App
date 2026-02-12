part of 'battery_bloc.dart';

class BatteryState extends Equatable {
  final BatterySettings settings;
  final int batteryLevel;
  final bool isCharging;

  const BatteryState({
    required this.settings,
    required this.batteryLevel,
    required this.isCharging,
  });

  BatteryState copyWith({
    BatterySettings? settings,
    int? batteryLevel,
    bool? isCharging,
  }) => BatteryState(
        settings: settings ?? this.settings,
        batteryLevel: batteryLevel ?? this.batteryLevel,
        isCharging: isCharging ?? this.isCharging,
      );

  @override
  List<Object> get props => [settings, batteryLevel, isCharging];
}