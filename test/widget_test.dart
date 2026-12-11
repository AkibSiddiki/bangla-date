import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:bangla_date/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders today Bangla date and version footer', (tester) async {
    await tester.pumpWidget(const BanglaDateApp());
    await tester.pump();

    final expectedDate = BanglaDate.fromGregorian(DateTime.now()).formatted;
    expect(find.text(expectedDate), findsOneWidget);
    expect(find.text('v1.0.0'), findsOneWidget);
  });
}
