import 'package:flutter_test/flutter_test.dart';
import 'package:sos_location_app/main.dart';

void main() {
  testWidgets('App launches correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const SOSLocationApp());
    expect(find.text('SOS Location'), findsOneWidget);
  });
}
