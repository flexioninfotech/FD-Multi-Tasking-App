import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather__charge/theme.dart';
import 'package:weather__charge/data/services/storage_service.dart';
import 'package:weather__charge/data/services/notification_service.dart';
import 'package:weather__charge/presentation/bloc/theme/theme_bloc.dart';
import 'package:weather__charge/presentation/bloc/battery/battery_bloc.dart';
import 'package:weather__charge/presentation/bloc/weather/weather_bloc.dart';
import 'package:weather__charge/presentation/bloc/parking/parking_bloc.dart';
import 'package:weather__charge/presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.initialize();
  await NotificationService.initialize();
  await NotificationService.requestPermissions();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeBloc()..add(const ThemeInitialized())),
        BlocProvider(create: (context) => BatteryBloc()),
        BlocProvider(create: (context) => WeatherBloc()),
        BlocProvider(create: (context) => ParkingBloc()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Smart Reminders',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
