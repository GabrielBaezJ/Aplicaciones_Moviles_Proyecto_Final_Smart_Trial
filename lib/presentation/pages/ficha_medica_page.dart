import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/ficha_medica.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/ficha_medica_viewmodel.dart';
import '../widgets/atoms/app_button.dart';

/// Formulario de la ficha médica. Ningún dato es obligatorio.
class FichaMedicaPage extends StatefulWidget {
  const FichaMedicaPage({super.key});

  @override
  State<FichaMedicaPage> createState() => _FichaMedicaPageState();
}

class _FichaMedicaPageState extends State<FichaMedicaPage> {
  late final String _uid = context.read<AuthViewModel>().usuario?.uid ?? '';
  late final FichaMedica _inicial = context.read<FichaMedicaViewModel>().leer(_uid);
  late String _tipoSangre = _inicial.tipoSangre;
  late final _alergias = TextEditingController(text: _inicial.alergias);
  late final _condiciones = TextEditingController(text: _inicial.condiciones);
  late final _medicamentos = TextEditingController(text: _inicial.medicamentos);
  late final _notas = TextEditingController(text: _inicial.notas);

  @override
  void dispose() {
    _alergias.dispose();
    _condiciones.dispose();
    _medicamentos.dispose();
    _notas.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final mensajes = ScaffoldMessenger.of(context);
    await context.read<FichaMedicaViewModel>().guardar(
          _uid,
          FichaMedica(
            tipoSangre: _tipoSangre,
            alergias: _alergias.text.trim(),
            condiciones: _condiciones.text.trim(),
            medicamentos: _medicamentos.text.trim(),
            notas: _notas.text.trim(),
          ),
        );
    mensajes.showSnackBar(const SnackBar(content: Text('Ficha médica guardada')));
    if (mounted) context.pop();
  }

  Widget _campo(TextEditingController c, String etiqueta, String ejemplo) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: TextField(
          controller: c,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: etiqueta, hintText: ejemplo),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ficha médica')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Todo es opcional. Se guarda en este celular y se muestra en Emergencia.'),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _tipoSangre,
                decoration: const InputDecoration(labelText: 'Tipo de sangre'),
                items: [
                  const DropdownMenuItem(value: '', child: Text('Sin indicar')),
                  for (final t in FichaMedica.tiposSangre) DropdownMenuItem(value: t, child: Text(t)),
                ],
                onChanged: (v) => _tipoSangre = v ?? '',
              ),
              _campo(_alergias, 'Alergias', 'Penicilina, picaduras de abeja'),
              _campo(_condiciones, 'Enfermedades', 'Diabetes, presión alta'),
              _campo(_medicamentos, 'Medicamentos', 'Nombre y dosis'),
              _campo(_notas, 'Otras notas', 'Seguro médico, a quién avisar'),
              const SizedBox(height: 20),
              AppButton(etiqueta: 'Guardar', icono: Icons.save, onPressed: _guardar),
            ],
          ),
        ),
      );
}
