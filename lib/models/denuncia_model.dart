import 'package:cloud_firestore/cloud_firestore.dart';

class Denuncia {
  String? id;
  String titulo;
  String descripcion;
  String ubicacion;
  String estado;
  String ciudadano;
  String telefono;
  DateTime fechaRegistro;

  Denuncia({
    this.id,
    required this.titulo,
    required this.descripcion,
    required this.ubicacion,
    required this.estado,
    required this.ciudadano,
    required this.telefono,
    required this.fechaRegistro,
  });

  factory Denuncia.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Denuncia(
      id: doc.id,
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      ubicacion: data['ubicacion'] ?? '',
      estado: data['estado'] ?? 'Pendiente',
      ciudadano: data['ciudadano'] ?? '',
      telefono: data['telefono_ciudadano'] ?? '',
      fechaRegistro: (data['fecha_registro'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'ubicacion': ubicacion,
      'estado': estado,
      'ciudadano': ciudadano,
      'telefono_ciudadano': telefono,
      'fecha_registro': Timestamp.fromDate(fechaRegistro),
    };
  }
}