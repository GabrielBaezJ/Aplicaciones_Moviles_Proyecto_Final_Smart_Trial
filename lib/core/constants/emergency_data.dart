/// Información de emergencia disponible SIN conexión (datos embebidos en la app).
/// Verifica los números antes de publicar la app.
class NumeroEmergencia {
  final String nombre;
  final String telefono;
  final String detalle;
  const NumeroEmergencia(this.nombre, this.telefono, this.detalle);
}

abstract final class EmergencyData {
  static const numeros = <NumeroEmergencia>[
    NumeroEmergencia('ECU 911', '911', 'Emergencias integradas (todo el Ecuador)'),
    NumeroEmergencia('Policía Nacional', '101', 'Seguridad y auxilio'),
    NumeroEmergencia('Cuerpo de Bomberos', '102', 'Incendios y rescate'),
    NumeroEmergencia('Emergencias médicas', '131', 'Ambulancia'),
    NumeroEmergencia('Cruz Roja Ecuatoriana', '132', 'Primeros auxilios y rescate'),
  ];

  static const protocoloPerdido = <String>[
    'Detente y mantén la calma. No sigas avanzando sin rumbo.',
    'Abre la pestaña Emergencia y revisa tus coordenadas actuales.',
    'Regresa por tu rastro (la app muestra tu recorrido y el sendero).',
    'Si tienes señal, llama al 911 e indica tus coordenadas.',
    'Si no hay señal, permanece visible, abrígate y usa un silbato (3 toques = auxilio).',
    'Ahorra batería: activa modo avión y brillo bajo.',
  ];

  static const primerosAuxilios = <String>[
    'Hipotermia: retira ropa húmeda, abriga, ofrece bebida caliente (si está consciente).',
    'Torcedura: reposo, vendaje compresivo y elevación; evita apoyar el pie.',
    'Mal de altura: desciende, hidrátate y descansa. Si hay confusión, desciende de inmediato.',
    'Hemorragia: presión directa con tela limpia y elevar la zona.',
    'Deshidratación: sombra, sorbos pequeños de agua y sales de rehidratación.',
  ];
}
