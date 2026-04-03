import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_place/app/safe_place_app.dart';

void main() {
  testWidgets('renders auth screen and allows creating a mock user', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SafePlaceApp());

    expect(find.text('Safe Place'), findsAtLeastNWidgets(1));
    expect(find.text('Acceso a Safe Place'), findsOneWidget);

    await tester.ensureVisible(find.text('Registrarse'));
    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('register-name-field')));
    await tester.enterText(
      find.byKey(const Key('register-name-field')),
      'Denni',
    );
    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'denni@correo.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password-field')),
      'Contrasena123',
    );

    await tester.tap(find.byKey(const Key('auth-submit-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Hola, Denni'), findsOneWidget);
    expect(find.text('Mapa de zonas'), findsOneWidget);
    expect(find.text('Panel contextual'), findsOneWidget);
  });
}
