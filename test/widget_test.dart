import 'package:flutter_test/flutter_test.dart';
import 'package:diplomaa/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EduSpaceApp());
    expect(find.byType(EduSpaceApp), findsOneWidget);
  });
}
