import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather__charge/presentation/bloc/weather/weather_bloc.dart';
import 'package:weather__charge/presentation/widgets/glass_card.dart';
import 'package:weather__charge/presentation/widgets/weather_icon.dart';
import 'package:weather__charge/data/services/weather_service.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<WeatherBloc>().add(const WeatherRefreshed());
          },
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
                    'Weather Alert',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  centerTitle: true,
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      context.read<WeatherBloc>().add(const WeatherRefreshed());
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BlocBuilder<WeatherBloc, WeatherState>(
                    builder: (context, state) {
                      if (state is WeatherLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(64),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      if (state is WeatherError) {
                        return GlassCard(
                          child: Column(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64,
                                color: theme.colorScheme.error,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Weather Unavailable',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.message,
                                style: theme.textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  context.read<WeatherBloc>().add(const WeatherRequested());
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state is WeatherLoaded || state is WeatherRefreshing) {
                        final weatherData = state is WeatherLoaded 
                            ? state.weatherData 
                            : (state as WeatherRefreshing).weatherData;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Main Weather Card
                            GlassCard(
                              child: Column(
                                children: [
                                  WeatherIcon(
                                    condition: weatherData.condition,
                                    size: 100,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    '${weatherData.temperature.round()}°C',
                                    style: theme.textTheme.displayMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    weatherData.description,
                                    style: theme.textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  if (state is WeatherRefreshing)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: LinearProgressIndicator(
                                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Weather Details
                            Row(
                              children: [
                                Expanded(
                                  child: GlassCard(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.water_drop,
                                          size: 32,
                                          color: theme.colorScheme.secondary,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${weatherData.humidity.round()}%',
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Humidity',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: GlassCard(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.air,
                                          size: 32,
                                          color: theme.colorScheme.tertiary,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${weatherData.windSpeed.round()} km/h',
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Wind Speed',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Clothing Suggestion
                            GlassCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.checkroom,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Clothing Suggestion',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    weatherData.clothingSuggestion,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Last Updated
                            Center(
                              child: Text(
                                'Last updated: ${weatherData.lastUpdated.hour}:${weatherData.lastUpdated.minute.toString().padLeft(2, '0')}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            const SizedBox(height: 100),
                          ],
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}