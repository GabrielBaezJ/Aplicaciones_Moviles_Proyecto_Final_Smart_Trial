class ContactoEmergencia {
  final String id;
  final String usuarioId;
  final String nombre;
  final String telefono;
  final String descripcion;
  const ContactoEmergencia({
    required this.id,
    required this.usuarioId,
    required this.nombre,
    required this.telefono,
    this.descripcion = '',
  });
}
