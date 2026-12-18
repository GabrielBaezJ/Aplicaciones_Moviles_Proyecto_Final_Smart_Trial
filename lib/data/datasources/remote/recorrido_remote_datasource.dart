import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/alerta.dart';
import '../../../domain/entities/punto_geografico.dart';
import '../../../domain/entities/recorrido.dart';
import '../../models/recorrido_model.dart';

class RecorridoRemoteDataSource {
  RecorridoRemoteDataSource(this._fs);
  final FirebaseFirestore _fs;

  Future<void> subir(Recorrido r, List<Alerta> alertas, List<PuntoGeografico> puntos) {
    return _fs
        .collection('usuarios')
        .doc(r.usuarioId)
        .collection('recorridos')
        .doc(r.id)
        .set(RecorridoModel.toFirestore(r, alertas, puntos));
  }
}
