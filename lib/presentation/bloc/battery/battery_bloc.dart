import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:battery_plus/battery_plus.dart' as battery_plus;
import 'package:weather__charge/data/models/battery_settings.dart';
import 'package:weather__charge/data/services/storage_service.dart';
import 'package:weather__charge/data/services/notification_service.dart';

part 'battery_event.dart';
part 'battery_state.dart';

class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  final battery_plus.Battery _battery = battery_plus.Battery();
  Timer? _timer;
  int _lastNotifiedLevel = -1;

  BatteryBloc() : super(BatteryState(
    settings: StorageService.loadBatterySettings(),
    batteryLevel: 0,
    isCharging: false,
  )) {
    on<BatteryInitialized>(_onBatteryInitialized);
    on<BatterySettingsUpdated>(_onBatterySettingsUpdated);
    on<BatteryLevelUpdated>(_onBatteryLevelUpdated);
    
    add(const BatteryInitialized());
  }

  void _onBatteryInitialized(BatteryInitialized event, Emitter<BatteryState> emit) async {
    final batteryLevel = await _battery.batteryLevel;
    final batteryState = await _battery.batteryState;
    
    emit(state.copyWith(
      batteryLevel: batteryLevel,
      isCharging: batteryState == battery_plus.BatteryState.charging,
    ));

    _startBatteryMonitoring();
  }

  void _onBatterySettingsUpdated(BatterySettingsUpdated event, Emitter<BatteryState> emit) async {
    await StorageService.saveBatterySettings(event.settings);
    emit(state.copyWith(settings: event.settings));
  }

  void _onBatteryLevelUpdated(BatteryLevelUpdated event, Emitter<BatteryState> emit) async {
    emit(state.copyWith(
      batteryLevel: event.batteryLevel,
      isCharging: event.isCharging,
    ));

    _checkBatteryNotifications(event.batteryLevel);
  }

  void _startBatteryMonitoring() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      final batteryLevel = await _battery.batteryLevel;
      final batteryState = await _battery.batteryState;
      
      add(BatteryLevelUpdated(
        batteryLevel: batteryLevel,
        isCharging: batteryState == battery_plus.BatteryState.charging,
      ));
    });
  }

  void _checkBatteryNotifications(int batteryLevel) {
    if (!state.settings.notificationsEnabled || !state.settings.isEnabled) return;

    bool shouldNotify = false;
    String message = '';

    if (batteryLevel <= state.settings.lowBatteryLevel && _lastNotifiedLevel != state.settings.lowBatteryLevel) {
      shouldNotify = true;
      message = 'Battery is low at $batteryLevel%. Please charge your device.';
      _lastNotifiedLevel = state.settings.lowBatteryLevel;
    } else if (batteryLevel <= state.settings.mediumBatteryLevel && 
               batteryLevel > state.settings.lowBatteryLevel && 
               _lastNotifiedLevel != state.settings.mediumBatteryLevel) {
      shouldNotify = true;
      message = 'Battery is at $batteryLevel%. Consider charging soon.';
      _lastNotifiedLevel = state.settings.mediumBatteryLevel;
    } else if (batteryLevel >= state.settings.highBatteryLevel && state.isCharging && 
               _lastNotifiedLevel != state.settings.highBatteryLevel) {
      shouldNotify = true;
      message = 'Battery is charged to $batteryLevel%. You can unplug the charger.';
      _lastNotifiedLevel = state.settings.highBatteryLevel;
    }

    if (shouldNotify) {
      NotificationService.showBatteryNotification(
        batteryLevel: batteryLevel,
        message: message,
      );
    }

    // Reset notification flag when battery level changes significantly
    if ((batteryLevel - _lastNotifiedLevel).abs() > 10) {
      _lastNotifiedLevel = -1;
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}