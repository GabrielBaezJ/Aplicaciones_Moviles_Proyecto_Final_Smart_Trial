/// Datos de salud opcionales para quien auxilie a la persona.
class FichaMedica {
  final String tipoSangre;
  final String alergias;
  final String condiciones;
  final String medicamentos;
  final String notas;
  const FichaMedica({
    this.tipoSangre = '',
    this.alergias = '',
    this.condiciones = '',
    this.medicamentos = '',
    this.notas = '',
  });

  static const tiposSangre = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  /// Solo los datos llenados, como pares (nombre, valor).
  List<(String, String)> get datos => [
        for (final d in [
          ('Tipo de sangre', tipoSangre),
          ('Alergias', alergias),
          ('Enfermedades', condiciones),
          ('Medicamentos', medicamentos),
          ('Notas', notas),
        ])
          if (d.$2.isNotEmpty) d,
      ];

  bool get vacia => datos.isEmpty;
}
