import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:weather__charge/data/services/storage_service.dart';

part 'theme_event.dart';
part 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeState(isDarkMode: StorageService.loadThemeMode())) {
    on<ThemeToggled>(_onThemeToggled);
    on<ThemeInitialized>(_onThemeInitialized);
  }

  void _onThemeToggled(ThemeToggled event, Emitter<ThemeState> emit) async {
    final newDarkMode = !state.isDarkMode;
    await StorageService.saveThemeMode(newDarkMode);
    emit(ThemeState(isDarkMode: newDarkMode));
  }

  void _onThemeInitialized(ThemeInitialized event, Emitter<ThemeState> emit) {
    final isDarkMode = StorageService.loadThemeMode();
    emit(ThemeState(isDarkMode: isDarkMode));
  }
}