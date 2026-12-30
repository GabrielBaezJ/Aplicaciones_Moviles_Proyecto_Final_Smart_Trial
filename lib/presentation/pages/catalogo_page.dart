import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodels/catalogo_viewmodel.dart';
import '../viewmodels/sync_viewmodel.dart';
import '../widgets/molecules/dificultad_filter_bar.dart';
import '../widgets/molecules/empty_state.dart';
import '../widgets/molecules/sendero_card.dart';
import '../widgets/templates/seccion_template.dart';

class CatalogoPage extends StatelessWidget {
  const CatalogoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogoViewModel>();
    final sync = context.read<SyncViewModel>();
    final lista = vm.senderos;

    return SeccionTemplate(
      titulo: 'Senderos',
      acciones: [
        IconButton(
          icon: const Icon(Icons.explore),
          tooltip: 'Brújula',
          onPressed: () => context.push('/brujula'),
        ),
      ],
      fab: FloatingActionButton.extended(
        onPressed: () => context.push('/grabacion'),
        icon: const Icon(Icons.fiber_manual_record),
        label: const Text('Recorrido libre'),
      ),
      cuerpo: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: vm.buscar,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o provincia',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: DificultadFilterBar(seleccion: vm.filtro, onChanged: vm.filtrar),
            ),
          ),
          Expanded(
            child: vm.cargando && lista.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      await sync.sincronizar();
                      await vm.cargar();
                    },
                    child: lista.isEmpty
                        ? ListView(children: const [
                            SizedBox(height: 40),
                            EmptyState(
                              icono: Icons.landscape,
                              titulo: 'No hay senderos',
                              mensaje: 'Prueba con otro filtro o desliza hacia abajo para actualizar.',
                            ),
                          ])
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                            itemCount: lista.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (_, i) => SenderoCard(
                              sendero: lista[i],
                              onTap: () => context.push('/sendero/${lista[i].id}'),
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
