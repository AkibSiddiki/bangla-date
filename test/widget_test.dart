import 'package:bangla_date/calendar/bangla_date.dart';
import 'package:bangla_date/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders all 3 tabs and today Bangla date with version footer',
      (tester) async {
    await tester.pumpWidget(const BanglaDateApp());
    await tester.pump();

    final banglaDate = BanglaDate.fromGregorian(DateTime.now());
    expect(find.text(banglaDate.formatted), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('v1.1.0'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('v1.1.0'), findsOneWidget);

    expect(find.text('আজ'), findsOneWidget);
    expect(find.text('পঞ্জিকা'), findsOneWidget);
    expect(find.text('বাংলাদেশ'), findsOneWidget);

    await tester.tap(find.text('পঞ্জিকা'));
    await tester.pump();
    expect(find.text('রবি'), findsOneWidget);
    expect(find.text('শুক্র'), findsOneWidget);

    await tester.tap(find.text('বাংলাদেশ'));
    await tester.pump();
    expect(find.text('খাবার ও মৌসুমি ফল'), findsOneWidget);
  });
}
