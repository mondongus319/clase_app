// Prueba de humo (smoke test) de PlanIA.
// Verifica que la aplicación arranca correctamente y que el sidebar
// y la pantalla "Nuevo Plan" se muestran al iniciar.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ayudaprofes/app/app.dart';

void main() {
  testWidgets('PlanIA arranca y muestra el sidebar con Nuevo Plan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PlanIAApp());
    await tester.pumpAndSettle();

    // El nombre de la app debe estar visible en el sidebar.
    expect(find.text('PlanIA'), findsOneWidget);

    // El ítem "Nuevo Plan" debe existir y estar seleccionado por defecto.
    expect(find.text('Nuevo Plan'), findsOneWidget);

    // La pantalla de Nuevo Plan (esqueleto actual) debe mostrarse.
    expect(find.text('Formulario de Nuevo Plan (Etapa 4)'), findsOneWidget);
  });
}