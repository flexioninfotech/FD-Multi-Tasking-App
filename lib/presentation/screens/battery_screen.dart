import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather__charge/presentation/bloc/battery/battery_bloc.dart';
import 'package:weather__charge/presentation/widgets/animated_battery.dart';
import 'package:weather__charge/presentation/widgets/glass_card.dart';

class BatteryScreen extends StatelessWidget {
  const BatteryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<BatteryBloc, BatteryState>(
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
                      'Battery Monitor',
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
                        // Battery Status Card
                        GlassCard(
                          child: Column(
                            children: [
                              AnimatedBattery(
                                level: state.batteryLevel,
                                isCharging: state.isCharging,
                                size: 120,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '${state.batteryLevel}%',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.isCharging ? 'Charging' : 'Not Charging',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: state.isCharging 
                                      ? theme.colorScheme.secondary
                                      : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Settings Card
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.settings,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Notification Settings',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              SwitchListTile(
                                title: Text('Enable Notifications'),
                                value: state.settings.notificationsEnabled,
                                onChanged: (value) {
                                  context.read<BatteryBloc>().add(
                                    BatterySettingsUpdated(
                                      state.settings.copyWith(notificationsEnabled: value),
                                    ),
                                  );
                                },
                              ),
                              
                              if (state.settings.notificationsEnabled) ...[
                                const Divider(),
                                ListTile(
                                  title: Text('Low Battery Alert'),
                                  subtitle: Text('${state.settings.lowBatteryLevel}%'),
                                  trailing: SizedBox(
                                    width: 150,
                                    child: Slider(
                                      value: state.settings.lowBatteryLevel.toDouble(),
                                      min: 5,
                                      max: 30,
                                      divisions: 5,
                                      label: '${state.settings.lowBatteryLevel}%',
                                      onChanged: (value) {
                                        context.read<BatteryBloc>().add(
                                          BatterySettingsUpdated(
                                            state.settings.copyWith(lowBatteryLevel: value.round()),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                
                                ListTile(
                                  title: Text('Medium Battery Alert'),
                                  subtitle: Text('${state.settings.mediumBatteryLevel}%'),
                                  trailing: SizedBox(
                                    width: 150,
                                    child: Slider(
                                      value: state.settings.mediumBatteryLevel.toDouble(),
                                      min: 30,
                                      max: 70,
                                      divisions: 8,
                                      label: '${state.settings.mediumBatteryLevel}%',
                                      onChanged: (value) {
                                        context.read<BatteryBloc>().add(
                                          BatterySettingsUpdated(
                                            state.settings.copyWith(mediumBatteryLevel: value.round()),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                
                                ListTile(
                                  title: Text('High Battery Alert'),
                                  subtitle: Text('${state.settings.highBatteryLevel}%'),
                                  trailing: SizedBox(
                                    width: 150,
                                    child: Slider(
                                      value: state.settings.highBatteryLevel.toDouble(),
                                      min: 70,
                                      max: 95,
                                      divisions: 5,
                                      label: '${state.settings.highBatteryLevel}%',
                                      onChanged: (value) {
                                        context.read<BatteryBloc>().add(
                                          BatterySettingsUpdated(
                                            state.settings.copyWith(highBatteryLevel: value.round()),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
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
    );
  }
}