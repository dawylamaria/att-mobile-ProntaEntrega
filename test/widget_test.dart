import 'package:flutter_test/flutter_test.dart';

import 'package:prontaentrega/main.dart';

void main() {
  testWidgets('App inicializa', (WidgetTester tester) async {
    await tester.pumpWidget(const ProntaEntregaApp());
    expect(find.text('ProntaEntrega'), findsWidgets);
  });
}
