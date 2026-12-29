/// Hace de cámara en la demo, para no pedir permisos en el navegador.
String fotoDelPaquete(int orden) =>
    'assets/fotos/paquete${(orden - 1) % 3 + 1}.webp';

const fotoDelLugar = 'assets/fotos/fachada.webp';
