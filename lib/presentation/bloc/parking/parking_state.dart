part of 'parking_bloc.dart';

class ParkingState extends Equatable {
  final ParkingTimer timer;
  final DateTime lastUpdate;

  ParkingState({
    required this.timer,
    DateTime? lastUpdate,
  }) : lastUpdate = lastUpdate ?? DateTime.now();

  ParkingState copyWith({
    ParkingTimer? timer,
    DateTime? lastUpdate,
  }) =>
      ParkingState(
        timer: timer ?? this.timer,
        lastUpdate: lastUpdate ?? this.lastUpdate,
      );

  @override
  List<Object> get props => [timer, lastUpdate];
}
