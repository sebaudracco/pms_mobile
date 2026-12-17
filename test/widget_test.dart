import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms_mobile/main.dart';

void main() {
  // Pantalla de teléfono (390 x 844, como el prototipo).
  void usePhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('El tablero muestra el proyecto y sus secciones', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const PmsApp());

    expect(find.text('TGS - Altamira'), findsOneWidget);
    expect(find.text('Headers'), findsOneWidget);
    expect(find.text('Índices de performance'), findsOneWidget);
  });

  testWidgets('Expandir abre el detalle de avance físico', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const PmsApp());

    await tester.scrollUntilVisible(find.text('Expandir'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Expandir'));
    await tester.pumpAndSettle();

    expect(find.text('Por fase'), findsOneWidget);
    expect(find.text('Total proyecto'), findsOneWidget);
  });

  testWidgets('El avatar abre el menú global', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const PmsApp());

    await tester.tap(find.text('JR'));
    await tester.pumpAndSettle();

    expect(find.text('Juan Rimazza'), findsOneWidget);
    expect(find.text('ACCESOS RÁPIDOS'), findsOneWidget);
  });

  testWidgets('"Más" abre el menú del proyecto', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const PmsApp());

    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();

    expect(find.text('VISTAS DEL PROYECTO'), findsOneWidget);
    expect(find.text('Milestones'), findsOneWidget);
  });
}
