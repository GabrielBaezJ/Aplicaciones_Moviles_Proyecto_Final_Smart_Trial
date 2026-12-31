import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/emergency_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/sms.dart';
import '../../core/utils/validators.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/emergencia_viewmodel.dart';
import '../viewmodels/ficha_medica_viewmodel.dart';
import '../widgets/molecules/confirmar_borrado.dart';
import '../widgets/molecules/contacto_tile.dart';
import '../widgets/molecules/enviar_sms.dart';
import '../widgets/molecules/ficha_medica_card.dart';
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

  /// Actualiza la ubicación antes de escribirla: la de pantalla puede ser antigua.
  Future<void> _enviarUbicacion() async {
    final vm = context.read<EmergenciaViewModel>();
    await vm.refrescarUbicacion();
    final u = vm.ubicacion;
    if (u == null || !mounted) return;
    await enviarPorSms(context, Sms.ubicacion(u.latitud, u.longitud));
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
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.rojoOscuro, AppTheme.rojo],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Icon(Icons.location_on, color: Colors.white),
                const SizedBox(width: 6),
                Expanded(child: Text('Tu ubicación actual', style: t.titleMedium?.copyWith(color: Colors.white))),
              ]),
              const SizedBox(height: 8),
              Text(
                u == null
                    ? (vm.buscandoUbicacion ? 'Buscando señal GPS…' : 'Sin ubicación todavía')
                    : Fmt.coordenadas(u.latitud, u.longitud),
                style: t.headlineSmall?.copyWith(color: Colors.white),
              ),
              if (u != null)
                Text('Altitud: ${Fmt.altitud(u.altitud)}', style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 4),
              Text('Dicta estas coordenadas al 911. El GPS funciona sin Internet.',
                  style: t.bodyMedium?.copyWith(color: Colors.white)),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.rojo,
                  minimumSize: const Size(64, 58),
                ),
                onPressed: () => _llamar('911'),
                icon: const Icon(Icons.call),
                label: const Text('Llamar al 911'),
              ),
              if (u != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: _botonSobreRojo,
                  onPressed: vm.buscandoUbicacion ? null : _enviarUbicacion,
                  icon: const Icon(Icons.sms),
                  label: const Text('Enviar mi ubicación por SMS'),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                OutlinedButton.icon(
                  style: _botonSobreRojo,
                  onPressed: vm.buscandoUbicacion ? null : vm.refrescarUbicacion,
                  icon: const Icon(Icons.my_location),
                  label: const Text('Actualizar'),
                ),
                if (u != null)
                  OutlinedButton.icon(
                    style: _botonSobreRojo,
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
          const SizedBox(height: 12),
          FichaMedicaCard(
            ficha: context.watch<FichaMedicaViewModel>().leer(uid),
            onTap: () => context.push('/ficha-medica'),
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
              onEliminar: () async {
                if (await confirmarBorrarContacto(context, c.nombre)) {
                  await vm.eliminar(uid, c.id);
                }
              },
            ),
          const SizedBox(height: 16),
          Text('Guías sin conexión', style: t.titleMedium),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              shape: const Border(),
              leading: const Icon(Icons.explore_off),
              title: const Text('Si me pierdo'),
              children: [for (var i = 0; i < EmergencyData.protocoloPerdido.length; i++) ListTile(dense: true, leading: Text('${i + 1}.'), title: Text(EmergencyData.protocoloPerdido[i]))],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              shape: const Border(),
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

final _botonSobreRojo = OutlinedButton.styleFrom(
  foregroundColor: Colors.white,
  disabledForegroundColor: Colors.white60,
  side: const BorderSide(color: Colors.white70),
);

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
      // Con el teclado abierto queda poco alto: el formulario debe poder desplazarse.
      scrollable: true,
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
