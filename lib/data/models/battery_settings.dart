import 'package:equatable/equatable.dart';

class BatterySettings extends Equatable {
  final bool isEnabled;
  final int lowBatteryLevel;
  final int mediumBatteryLevel;
  final int highBatteryLevel;
  final bool notificationsEnabled;

  const BatterySettings({
    this.isEnabled = true,
    this.lowBatteryLevel = 20,
    this.mediumBatteryLevel = 50,
    this.highBatteryLevel = 80,
    this.notificationsEnabled = true,
  });

  BatterySettings copyWith({
    bool? isEnabled,
    int? lowBatteryLevel,
    int? mediumBatteryLevel,
    int? highBatteryLevel,
    bool? notificationsEnabled,
  }) => BatterySettings(
        isEnabled: isEnabled ?? this.isEnabled,
        lowBatteryLevel: lowBatteryLevel ?? this.lowBatteryLevel,
        mediumBatteryLevel: mediumBatteryLevel ?? this.mediumBatteryLevel,
        highBatteryLevel: highBatteryLevel ?? this.highBatteryLevel,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  Map<String, dynamic> toJson() => {
        'isEnabled': isEnabled,
        'lowBatteryLevel': lowBatteryLevel,
        'mediumBatteryLevel': mediumBatteryLevel,
        'highBatteryLevel': highBatteryLevel,
        'notificationsEnabled': notificationsEnabled,
      };

  factory BatterySettings.fromJson(Map<String, dynamic> json) => BatterySettings(
        isEnabled: json['isEnabled'] ?? true,
        lowBatteryLevel: json['lowBatteryLevel'] ?? 20,
        mediumBatteryLevel: json['mediumBatteryLevel'] ?? 50,
        highBatteryLevel: json['highBatteryLevel'] ?? 80,
        notificationsEnabled: json['notificationsEnabled'] ?? true,
      );

  @override
  List<Object?> get props => [isEnabled, lowBatteryLevel, mediumBatteryLevel, highBatteryLevel, notificationsEnabled];
}