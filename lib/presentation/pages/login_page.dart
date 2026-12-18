import 'package:flutter/material.dart';

import '../widgets/organisms/auth_form.dart';
import '../widgets/templates/auth_template.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) => const AuthTemplate(
        titulo: 'Bienvenido',
        subtitulo: 'Inicia sesión para guardar y sincronizar tus recorridos. '
            'El primer inicio requiere Internet; después la app funciona sin conexión.',
        formulario: AuthForm(registro: false),
      );
}
