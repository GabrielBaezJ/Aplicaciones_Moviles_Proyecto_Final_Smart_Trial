import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/repositories/dispositivo_repositories.dart';
import '../viewmodels/brujula_viewmodel.dart';
import '../widgets/molecules/alerta_banner.dart';
import '../widgets/organisms/compass_dial.dart';

class BrujulaPage extends StatelessWidget {
  const BrujulaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BrujulaViewModel>(
      create: (c) => BrujulaViewModel(c.read<SensoresRepository>())..iniciar(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Brújula digital')),
        body: Consumer<BrujulaViewModel>(
          builder: (_, vm, __) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (vm.error != null) AlertaBanner(mensaje: vm.error!) else CompassDial(rumbo: vm.rumbo, tamano: 300),
                  const SizedBox(height: 24),
                  Text(
                    'Rumbo magnético (acelerómetro + magnetómetro). Sostén el teléfono horizontal y '
                    'calíbralo moviéndolo en forma de “8”. Aléjate de objetos metálicos e imanes.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
