import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/main.dart';

void main() {
  testWidgets('home displays music selection', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('АЯЫГ ТАА'), findsOneWidget);
    expect(find.text('Уран бүтээлч'), findsOneWidget);
    expect(find.text('Эхлүүлэх →'), findsOneWidget);
  });
}
