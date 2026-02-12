import 'package:equatable/equatable.dart';

enum ParkingTimerStatus {
  stopped,
  running,
  expired,
}

class ParkingTimer extends Equatable {
  final Duration duration;
  final DateTime? startTime;
  final ParkingTimerStatus status;
  final String location;
  final bool reminderEnabled;
  final Duration reminderBefore;

  const ParkingTimer({
    required this.duration,
    this.startTime,
    this.status = ParkingTimerStatus.stopped,
    this.location = '',
    this.reminderEnabled = true,
    this.reminderBefore = const Duration(minutes: 15),
  });

  ParkingTimer copyWith({
    Duration? duration,
    DateTime? startTime,
    ParkingTimerStatus? status,
    String? location,
    bool? reminderEnabled,
    Duration? reminderBefore,
  }) =>
      ParkingTimer(
        duration: duration ?? this.duration,
        startTime: startTime ?? this.startTime,
        status: status ?? this.status,
        location: location ?? this.location,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderBefore: reminderBefore ?? this.reminderBefore,
      );

  Duration get remainingTime {
    if (status == ParkingTimerStatus.stopped) {
      return duration;
    }
    if (startTime == null || status != ParkingTimerStatus.running) {
      return Duration.zero;
    }
    final elapsed = DateTime.now().difference(startTime!);
    final remaining = duration - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool get isExpired =>
      remainingTime == Duration.zero && status == ParkingTimerStatus.running;

  double get progress {
    if (startTime == null || status != ParkingTimerStatus.running) {
      return 0.0;
    }
    final elapsed = DateTime.now().difference(startTime!);
    return (elapsed.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'duration': duration.inMilliseconds,
        'startTime': startTime?.toIso8601String(),
        'status': status.name,
        'location': location,
        'reminderEnabled': reminderEnabled,
        'reminderBefore': reminderBefore.inMilliseconds,
      };

  factory ParkingTimer.fromJson(Map<String, dynamic> json) => ParkingTimer(
        duration: Duration(milliseconds: json['duration']),
        startTime: json['startTime'] != null
            ? DateTime.parse(json['startTime'])
            : null,
        status: ParkingTimerStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ParkingTimerStatus.stopped,
        ),
        location: json['location'] ?? '',
        reminderEnabled: json['reminderEnabled'] ?? true,
        reminderBefore:
            Duration(milliseconds: json['reminderBefore'] ?? 900000),
      );

  @override
  List<Object?> get props =>
      [duration, startTime, status, location, reminderEnabled, reminderBefore];
}
