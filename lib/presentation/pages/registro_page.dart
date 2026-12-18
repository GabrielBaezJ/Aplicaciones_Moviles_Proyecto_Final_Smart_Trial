import 'package:flutter/material.dart';

import '../widgets/organisms/auth_form.dart';
import '../widgets/templates/auth_template.dart';

class RegistroPage extends StatelessWidget {
  const RegistroPage({super.key});
  @override
  Widget build(BuildContext context) => const AuthTemplate(
        titulo: 'Crear cuenta',
        subtitulo: 'Regístrate como excursionista.',
        formulario: AuthForm(registro: true),
      );
}
