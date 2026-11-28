
import 'package:flutter_test/flutter_test.dart';
import 'package:hikeventure/main.dart';

void main() {
  testWidgets('HIKEVENTURE app test', (WidgetTester tester) async {
    await tester.pumpWidget(const HikeVentureApp());

    expect(find.byType(HikeVentureApp), findsOneWidget);
  });
}
