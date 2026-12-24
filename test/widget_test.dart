import 'package:flutter_test/flutter_test.dart';
import 'package:galerie_inventaire/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GalerieApp());
    expect(find.text('Galerie Inventaire'), findsOneWidget);
    expect(find.text('Vérifier les mises à jour'), findsOneWidget);
  });
}