import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/emergency_data.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/emergencia_viewmodel.dart';
import '../widgets/molecules/contacto_tile.dart';
import '../widgets/templates/seccion_template.dart';

class EmergenciaPage extends StatefulWidget {
  const EmergenciaPage({super.key});
  @override
  State<EmergenciaPage> createState() => _EmergenciaPageState();
}

class _EmergenciaPageState extends State<EmergenciaPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthViewModel>().usuario?.uid;
      if (uid != null) context.read<EmergenciaViewModel>().cargar(uid);
    });
  }

  Future<void> _llamar(String tel) async {
    final ok = await launchUrl(Uri(scheme: 'tel', path: tel));
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo abrir el marcador.')));
    }
  }

  Future<void> _nuevoContacto() async {
    final r = await showDialog<({String nombre, String tel, String desc})>(
      context: context,
      builder: (_) => const _NuevoContactoDialog(),
    );
    if (r == null || !mounted) return;
    final uid = context.read<AuthViewModel>().usuario!.uid;
    await context.read<EmergenciaViewModel>().agregar(uid, r.nombre, r.tel, r.desc);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EmergenciaViewModel>();
    final uid = context.read<AuthViewModel>().usuario?.uid ?? '';
    final u = vm.ubicacion;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return SeccionTemplate(
      titulo: 'Emergencia',
      fab: FloatingActionButton.extended(
        onPressed: _nuevoContacto,
        icon: const Icon(Icons.person_add),
        label: const Text('Mi contacto'),
      ),
      cuerpo: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          Card(
            color: cs.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Tu ubicación actual', style: t.titleMedium?.copyWith(color: cs.onErrorContainer)),
                const SizedBox(height: 6),
                Text(
                  u == null ? (vm.buscandoUbicacion ? 'Buscando señal GPS…' : 'Sin ubicación todavía') : Fmt.coordenadas(u.latitud, u.longitud),
                  style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: cs.onErrorContainer),
                ),
                if (u != null) Text('Altitud: ${Fmt.altitud(u.altitud)}', style: TextStyle(color: cs.onErrorContainer)),
                const SizedBox(height: 4),
                Text('Dicta estas coordenadas al 911. El GPS funciona sin Internet.',
                    style: t.bodySmall?.copyWith(color: cs.onErrorContainer)),
                const SizedBox(height: 8),
                Row(children: [
                  OutlinedButton.icon(
                    onPressed: vm.buscandoUbicacion ? null : vm.refrescarUbicacion,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Actualizar'),
                  ),
                  const SizedBox(width: 8),
                  if (u != null)
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: 'Necesito ayuda. Ubicación: ${Fmt.coordenadas(u.latitud, u.longitud)}'));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coordenadas copiadas')));
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copiar'),
                    ),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Text('Números de emergencia', style: t.titleMedium),
          for (final n in EmergencyData.numeros)
            ContactoTile(nombre: n.nombre, telefono: n.telefono, detalle: n.detalle, onLlamar: () => _llamar(n.telefono)),
          const SizedBox(height: 16),
          Text('Mis contactos de emergencia', style: t.titleMedium),
          if (vm.contactos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Agrega familiares o guías para tenerlos disponibles sin conexión.'),
            ),
          for (final c in vm.contactos)
            ContactoTile(
              nombre: c.nombre,
              telefono: c.telefono,
              detalle: c.descripcion,
              onLlamar: () => _llamar(c.telefono),
              onEliminar: () => vm.eliminar(uid, c.id),
            ),
          const SizedBox(height: 16),
          Text('Guías sin conexión', style: t.titleMedium),
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.explore_off),
              title: const Text('Si me pierdo'),
              children: [for (var i = 0; i < EmergencyData.protocoloPerdido.length; i++) ListTile(dense: true, leading: Text('${i + 1}.'), title: Text(EmergencyData.protocoloPerdido[i]))],
            ),
          ),
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.medical_services),
              title: const Text('Primeros auxilios básicos'),
              children: [for (final p in EmergencyData.primerosAuxilios) ListTile(dense: true, leading: const Icon(Icons.circle, size: 8), title: Text(p))],
            ),
          ),
        ],
      ),
    );
  }
}

class _NuevoContactoDialog extends StatefulWidget {
  const _NuevoContactoDialog();
  @override
  State<_NuevoContactoDialog> createState() => _NuevoContactoDialogState();
}

class _NuevoContactoDialogState extends State<_NuevoContactoDialog> {
  final _key = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _tel = TextEditingController();
  final _desc = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    _tel.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo contacto'),
      content: Form(
        key: _key,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre'), validator: Validators.nombre),
          const SizedBox(height: 10),
          TextFormField(
              controller: _tel,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Teléfono'),
              validator: Validators.telefono),
          const SizedBox(height: 10),
          TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Parentesco / nota (opcional)')),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            if (_key.currentState!.validate()) {
              Navigator.pop(context, (nombre: _nombre.text, tel: _tel.text, desc: _desc.text));
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
