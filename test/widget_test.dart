import 'package:flutter_test/flutter_test.dart';
import 'package:naranja_dashboard/main.dart';

void main() {
  testWidgets('Carga inicial de NaranjaDashboardApp',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NaranjaDashboardApp());
    expect(find.byType(NaranjaDashboardApp), findsOneWidget);
  });
}
