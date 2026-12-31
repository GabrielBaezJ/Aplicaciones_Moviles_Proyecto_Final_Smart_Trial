import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pry_smartrial/core/utils/formatters.dart';
import 'package:pry_smartrial/presentation/widgets/molecules/confirmar_borrado.dart';

void main() {
  test('dice el rumbo en palabras', () {
    expect(Fmt.direccion(0), 'norte');
    expect(Fmt.direccion(44), 'noreste');
    expect(Fmt.direccion(225), 'suroeste');
    expect(Fmt.direccion(359), 'norte');
  });

  for (final caso in [('Cancelar', false), ('Borrar', true)]) {
    testWidgets('al pulsar "${caso.$1}" la confirmación devuelve ${caso.$2}', (tester) async {
      bool? respuesta;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => respuesta = await confirmarBorrarContacto(context, 'Ana'),
              child: const Text('abrir'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ana'), findsOneWidget);

      await tester.tap(find.text(caso.$1));
      await tester.pumpAndSettle();
      expect(respuesta, caso.$2);
    });
  }
}
