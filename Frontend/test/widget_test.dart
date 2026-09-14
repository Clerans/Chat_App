import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_frontend/app/app.dart';

void main() {
  testWidgets('ChatApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ChatApp(),
      ),
    );

    expect(find.byType(ChatApp), findsOneWidget);
  });
}
