import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/alerta_banner.dart';
import '../molecules/recuperar_contrasena_dialog.dart';

/// Formulario de login o registro (con validaciones).
class AuthForm extends StatefulWidget {
  const AuthForm({super.key, required this.registro});
  final bool registro;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _key = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_key.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<AuthViewModel>();
    if (widget.registro) {
      await vm.registrar(_nombre.text, _email.text, _pass.text);
    } else {
      await vm.iniciarSesion(_email.text, _pass.text);
    }
    // La redirección a "/" la hace GoRouter al cambiar el estado de autenticación.
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.registro) ...[
            AppTextField(controller: _nombre, etiqueta: 'Nombre', icono: Icons.person, validator: Validators.nombre),
            const SizedBox(height: 14),
          ],
          AppTextField(
            controller: _email,
            etiqueta: 'Correo electrónico',
            icono: Icons.email,
            teclado: TextInputType.emailAddress,
            validator: Validators.email,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _pass,
            etiqueta: 'Contraseña',
            icono: Icons.lock,
            password: true,
            validator: Validators.password,
            accion: widget.registro ? TextInputAction.next : TextInputAction.done,
            onSubmitted: widget.registro ? null : (_) => _enviar(),
          ),
          if (!widget.registro)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => RecuperarContrasenaDialog(
                    correoInicial: _email.text,
                    enviar: vm.recuperarContrasena,
                  ),
                ),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
          if (widget.registro) ...[
            const SizedBox(height: 14),
            AppTextField(
              controller: _pass2,
              etiqueta: 'Confirmar contraseña',
              icono: Icons.lock_outline,
              password: true,
              validator: (v) => Validators.confirmar(v, _pass.text),
              accion: TextInputAction.done,
              onSubmitted: (_) => _enviar(),
            ),
          ],
          const SizedBox(height: 16),
          if (vm.error != null) ...[AlertaBanner(mensaje: vm.error!), const SizedBox(height: 12)],
          AppButton(
            etiqueta: widget.registro ? 'Crear cuenta' : 'Iniciar sesión',
            icono: widget.registro ? Icons.person_add : Icons.login,
            cargando: vm.cargando,
            onPressed: _enviar,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              vm.limpiarError();
              widget.registro ? context.go('/login') : context.go('/registro');
            },
            child: Text(widget.registro ? '¿Ya tienes cuenta? Inicia sesión' : '¿No tienes cuenta? Regístrate'),
          ),
        ],
      ),
    );
  }
}
