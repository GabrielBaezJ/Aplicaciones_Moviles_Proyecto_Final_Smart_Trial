import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/sendero.dart';
import '../../models/sendero_model.dart';

class SenderoRemoteDataSource {
  SenderoRemoteDataSource(this._fs);
  final FirebaseFirestore _fs;

  Future<List<Sendero>> obtenerCatalogo() async {
    final snap = await _fs.collection('senderos').get();
    return [
      for (final d in snap.docs)
        if (((d.data()['puntos'] as List?) ?? const []).length >= 6)
          SenderoModel.fromFirestore(d.id, d.data())
    ];
  }

  Future<void> publicar(List<Sendero> senderos) async {
    final batch = _fs.batch();
    for (final s in senderos) {
      batch.set(_fs.collection('senderos').doc(s.id), SenderoModel.toFirestore(s));
    }
    await batch.commit();
  }
}
