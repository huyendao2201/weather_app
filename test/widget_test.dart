import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/main.dart';

void main() {
  testWidgets('Weather app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WeatherApp());

    // Verify that the app title is displayed
    expect(find.textContaining('Thời tiết'), findsOneWidget);

    // Verify that the search button exists
    expect(find.text('Tìm kiếm'), findsOneWidget);
  });
}
