import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/denuncia_model.dart';

class FirestoreService {

  final CollectionReference _db = FirebaseFirestore.instance.collection('denuncias');

  Future<void> addDenuncia(Denuncia denuncia) {
    return _db.add(denuncia.toMap());
  }

  Stream<List<Denuncia>> getDenuncias() {
    return _db.orderBy('fecha_registro', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Denuncia.fromFirestore(doc)).toList();
    });
  }

  Future<void> updateDenuncia(Denuncia denuncia) {
    return _db.doc(denuncia.id).update(denuncia.toMap());
  }

  Future<void> deleteDenuncia(String id) {
    return _db.doc(id).delete();
  }
}