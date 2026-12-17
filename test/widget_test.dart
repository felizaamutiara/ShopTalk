
import 'package:flutter_test/flutter_test.dart';
import 'package:shoptalk/main.dart';

void main() {
  testWidgets('ShopTalk app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ShopTalkApp());

    expect(find.byType(ShopTalkApp), findsOneWidget);
  });
}
