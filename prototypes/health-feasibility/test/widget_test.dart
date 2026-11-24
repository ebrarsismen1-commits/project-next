import 'package:flutter_test/flutter_test.dart';
import 'package:health_feasibility/main.dart';

void main() {
  testWidgets('shows probe button', (tester) async {
    await tester.pumpWidget(const FeasibilityApp());
    expect(find.text('Run probe'), findsOneWidget);
  });
}
