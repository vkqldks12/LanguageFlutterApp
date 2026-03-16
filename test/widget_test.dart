import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hanja_app/main.dart';

void main() {
  testWidgets('App launches with splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HanjaApp()));
    expect(find.text('한자 나라'), findsOneWidget);
  });
}
