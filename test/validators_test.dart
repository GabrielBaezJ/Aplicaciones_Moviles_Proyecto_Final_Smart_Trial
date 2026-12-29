import 'package:flutter_test/flutter_test.dart';

import 'package:pry_smartrial/core/utils/validators.dart';

void main() {
  test('correo: acepta uno válido y rechaza uno incompleto', () {
    expect(Validators.email('ana@correo.com'), isNull);
    expect(Validators.email('ana@correo'), isNotNull);
    expect(Validators.email(''), isNotNull);
  });

  test('contraseña: exige al menos 6 caracteres', () {
    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('confirmación: las contraseñas deben coincidir', () {
    expect(Validators.confirmar('abc123', 'abc123'), isNull);
    expect(Validators.confirmar('abc124', 'abc123'), isNotNull);
  });
}
