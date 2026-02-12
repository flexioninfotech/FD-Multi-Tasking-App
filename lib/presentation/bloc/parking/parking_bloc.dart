import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:weather__charge/data/models/parking_timer.dart';
import 'package:weather__charge/data/services/storage_service.dart';
import 'package:weather__charge/data/services/notification_service.dart';

part 'parking_event.dart';
part 'parking_state.dart';

class ParkingBloc extends Bloc<ParkingEvent, ParkingState> {
  Timer? _timer;

  ParkingBloc()
      : super(ParkingState(
          timer: StorageService.loadParkingTimer() ??
              const ParkingTimer(duration: Duration(hours: 2)),
        )) {
    on<ParkingTimerStarted>(_onParkingTimerStarted);
    on<ParkingTimerStopped>(_onParkingTimerStopped);
    on<ParkingTimerUpdated>(_onParkingTimerUpdated);
    on<ParkingTimerTicked>(_onParkingTimerTicked);
    on<ParkingSettingsChanged>(_onParkingSettingsChanged);

    if (state.timer.status == ParkingTimerStatus.running) {
      _startTimer();
    }
  }

  void _onParkingTimerStarted(
      ParkingTimerStarted event, Emitter<ParkingState> emit) async {
    final startedTimer = state.timer.copyWith(
      startTime: DateTime.now(),
      status: ParkingTimerStatus.running,
      location: event.location,
    );

    await StorageService.saveParkingTimer(startedTimer);
    emit(state.copyWith(timer: startedTimer));

    _startTimer();
  }

  void _onParkingTimerStopped(
      ParkingTimerStopped event, Emitter<ParkingState> emit) async {
    final stoppedTimer = state.timer.copyWith(
      status: ParkingTimerStatus.stopped,
      startTime: null,
      location: '',
    );

    await StorageService.saveParkingTimer(stoppedTimer);
    emit(state.copyWith(timer: stoppedTimer));

    _timer?.cancel();
    await NotificationService.cancelAllNotifications();
  }

  void _onParkingTimerUpdated(
      ParkingTimerUpdated event, Emitter<ParkingState> emit) async {
    await StorageService.saveParkingTimer(event.timer);
    emit(state.copyWith(timer: event.timer));
  }

  void _onParkingTimerTicked(
      ParkingTimerTicked event, Emitter<ParkingState> emit) async {
    final currentTimer = state.timer;

    if (currentTimer.status == ParkingTimerStatus.running) {
      if (currentTimer.isExpired) {
        final expiredTimer =
            currentTimer.copyWith(status: ParkingTimerStatus.expired);
        await StorageService.saveParkingTimer(expiredTimer);
        emit(state.copyWith(timer: expiredTimer));

        await NotificationService.showParkingNotification(
          title: 'Parking Timer Expired!',
          message: 'Your parking time has expired. Please check your vehicle.',
        );

        _timer?.cancel();
      } else {
        emit(state.copyWith(
          timer: currentTimer,
          lastUpdate: DateTime.now(),
        ));
      }
    }
  }

  void _onParkingSettingsChanged(
      ParkingSettingsChanged event, Emitter<ParkingState> emit) async {
    final updatedTimer = state.timer.copyWith(
      duration: event.duration,
      reminderEnabled: event.reminderEnabled,
      reminderBefore: event.reminderBefore,
    );

    await StorageService.saveParkingTimer(updatedTimer);
    emit(state.copyWith(timer: updatedTimer));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      add(const ParkingTimerTicked());
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
