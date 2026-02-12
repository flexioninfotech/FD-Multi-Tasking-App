import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather__charge/presentation/bloc/parking/parking_bloc.dart';
import 'package:weather__charge/presentation/widgets/glass_card.dart';
import 'package:weather__charge/presentation/widgets/circular_timer.dart';
import 'package:weather__charge/data/models/parking_timer.dart';

class ParkingScreen extends StatefulWidget {
  const ParkingScreen({super.key});

  @override
  State<ParkingScreen> createState() => _ParkingScreenState();
}

class _ParkingScreenState extends State<ParkingScreen> {
  final _locationController = TextEditingController();
  Duration _selectedDuration = const Duration(minutes: 1);

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocListener<ParkingBloc, ParkingState>(
          listenWhen: (previous, current) =>
              previous.timer.status != current.timer.status &&
              current.timer.status == ParkingTimerStatus.stopped,
          listener: (context, state) {
            _locationController.clear();
          },
          child: BlocBuilder<ParkingBloc, ParkingState>(
            builder: (context, state) {
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 120,
                    floating: true,
                    pinned: true,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        'Parking Timer',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      centerTitle: true,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Timer Display Card
                          GlassCard(
                            child: Column(
                              children: [
                                CircularTimer(
                                  progress: state.timer.progress,
                                  remainingTime: state.timer.remainingTime,
                                  status: state.timer.status,
                                  size: 200,
                                ),
                                const SizedBox(height: 24),
                                if (state.timer.status ==
                                    ParkingTimerStatus.stopped) ...[
                                  Text(
                                    'Set Parking Duration',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildDurationChip(context,
                                          const Duration(minutes: 1), '1m'),
                                      _buildDurationChip(context,
                                          const Duration(minutes: 30), '30m'),
                                      _buildDurationChip(context,
                                          const Duration(hours: 1), '1h'),
                                      _buildDurationChip(context,
                                          const Duration(hours: 2), '2h'),
                                      _buildDurationChip(context,
                                          const Duration(hours: 4), '4h'),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: _locationController,
                                    decoration: InputDecoration(
                                      labelText: 'Location (Optional)',
                                      hintText: 'e.g., Mall parking lot',
                                      prefixIcon: const Icon(Icons.location_on),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        context.read<ParkingBloc>().add(
                                              ParkingTimerStarted(
                                                  location:
                                                      _locationController.text),
                                            );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            theme.colorScheme.primary,
                                        foregroundColor:
                                            theme.colorScheme.onPrimary,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      icon: const Icon(Icons.play_arrow),
                                      label: Text(
                                        'Start Timer',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  if (state.timer.location.isNotEmpty)
                                    Text(
                                      state.timer.location,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (state.timer.status ==
                                          ParkingTimerStatus.running)
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            context.read<ParkingBloc>().add(
                                                const ParkingTimerStopped());
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                theme.colorScheme.error,
                                            foregroundColor:
                                                theme.colorScheme.onError,
                                          ),
                                          icon: const Icon(Icons.stop),
                                          label: const Text('Stop'),
                                        ),
                                      if (state.timer.status ==
                                          ParkingTimerStatus.expired)
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            context.read<ParkingBloc>().add(
                                                const ParkingTimerStopped());
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                theme.colorScheme.secondary,
                                            foregroundColor:
                                                theme.colorScheme.onSecondary,
                                          ),
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Reset'),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Timer Info Card
                          if (state.timer.status != ParkingTimerStatus.stopped)
                            GlassCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Timer Information',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  _buildInfoRow(
                                    context,
                                    'Duration',
                                    _formatDuration(state.timer.duration),
                                    Icons.timer,
                                  ),
                                  const SizedBox(height: 8),
                                  if (state.timer.startTime != null)
                                    _buildInfoRow(
                                      context,
                                      'Started',
                                      '${state.timer.startTime!.hour}:${state.timer.startTime!.minute.toString().padLeft(2, '0')}',
                                      Icons.play_circle_outline,
                                    ),
                                  const SizedBox(height: 8),
                                  if (state.timer.startTime != null)
                                    _buildInfoRow(
                                      context,
                                      'Expires',
                                      '${state.timer.startTime!.add(state.timer.duration).hour}:${state.timer.startTime!.add(state.timer.duration).minute.toString().padLeft(2, '0')}',
                                      Icons.alarm,
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDurationChip(
      BuildContext context, Duration duration, String label) {
    final theme = Theme.of(context);
    final isSelected = _selectedDuration == duration;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedDuration = duration;
        });
        context.read<ParkingBloc>().add(
              ParkingSettingsChanged(
                duration: duration,
                reminderEnabled: true,
                reminderBefore: const Duration(minutes: 15),
              ),
            );
      },
      selectedColor: theme.colorScheme.primaryContainer,
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, String label, String value, IconData icon) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    } else {
      return '${minutes}m';
    }
  }
}
