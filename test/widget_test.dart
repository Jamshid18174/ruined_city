import 'package:flutter_test/flutter_test.dart';
import 'package:ruined_city/app.dart'; // Правильный импорт класса MyApp

void main() {
  testWidgets('Проверка запуска приложения и главного меню', (WidgetTester tester) async {
    // Запускаем приложение
    await tester.pumpWidget(const MyApp());

    // Ждем окончания всех анимаций перехода
    await tester.pumpAndSettle();

    // Проверяем, что на экране появились элементы главного меню
    expect(find.text('RUINED CITY'), findsOneWidget);
    expect(find.text('Играть'), findsOneWidget);
    expect(find.text('Настройки'), findsOneWidget);
  });
}