import 'package:flutter/widgets.dart';

/// Область навигации shell: даёт корневым экранам ветки кнопку «назад» к
/// предыдущей ветке/экрану, когда обычный маршрут не может сделать pop
/// (24.15). [onBack] == null — истории назад нет.
class AppNavigationBackScope extends InheritedWidget {
  const AppNavigationBackScope({
    super.key,
    required this.onBack,
    required super.child,
  });

  final VoidCallback? onBack;

  static AppNavigationBackScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppNavigationBackScope>();

  @override
  bool updateShouldNotify(AppNavigationBackScope oldWidget) =>
      onBack != oldWidget.onBack;
}
