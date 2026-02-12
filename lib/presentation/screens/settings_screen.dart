import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather__charge/presentation/bloc/theme/theme_bloc.dart';
import 'package:weather__charge/presentation/widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Settings',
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
                    // Theme Settings
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.palette,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Appearance',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          BlocBuilder<ThemeBloc, ThemeState>(
                            builder: (context, state) {
                              return SwitchListTile(
                                title: const Text('Dark Theme'),
                                subtitle: Text(state.isDarkMode ? 'Dark mode enabled' : 'Light mode enabled'),
                                value: state.isDarkMode,
                                onChanged: (value) {
                                  context.read<ThemeBloc>().add(const ThemeToggled());
                                },
                                secondary: Icon(
                                  state.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                                  color: theme.colorScheme.primary,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Notification Settings
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notifications,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Notifications',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.secondary.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.battery_charging_full,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            title: const Text('Battery Alerts'),
                            subtitle: const Text('Get notified about battery levels'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              // Navigate to battery settings (already in battery screen)
                            },
                          ),
                          
                          const Divider(),
                          
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.tertiary.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.wb_sunny,
                                color: theme.colorScheme.tertiary,
                              ),
                            ),
                            title: const Text('Weather Alerts'),
                            subtitle: const Text('Daily morning weather notifications'),
                            trailing: Switch(
                              value: true, // This would be controlled by settings
                              onChanged: (value) {
                                // Handle weather notification toggle
                              },
                            ),
                          ),
                          
                          const Divider(),
                          
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.local_parking,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            title: const Text('Parking Reminders'),
                            subtitle: const Text('Get reminded before parking expires'),
                            trailing: Switch(
                              value: true, // This would be controlled by settings
                              onChanged: (value) {
                                // Handle parking notification toggle
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // About Section
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'About',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          ListTile(
                            leading: const Icon(Icons.smartphone),
                            title: const Text('Smart Reminders'),
                            subtitle: const Text('Version 1.0.0'),
                          ),
                          
                          const Divider(),
                          
                          ListTile(
                            leading: const Icon(Icons.star),
                            title: const Text('Rate App'),
                            subtitle: const Text('Help us improve by rating the app'),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Thank you for your support!'),
                                ),
                              );
                            },
                          ),
                          
                          const Divider(),
                          
                          ListTile(
                            leading: const Icon(Icons.help),
                            title: const Text('Help & Support'),
                            subtitle: const Text('Get help using the app'),
                            onTap: () {
                              _showHelpDialog(context);
                            },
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
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Help & Support'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Battery Monitor:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Set custom battery level alerts\n• Monitor charging status\n• Get notifications when battery reaches set levels\n'),
                
                Text(
                  'Weather Alerts:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Get daily morning weather updates\n• Receive clothing suggestions\n• Pull to refresh for latest weather\n'),
                
                Text(
                  'Parking Timer:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• Set parking duration and location\n• Get reminders before expiration\n• Visual countdown with progress indicator'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}