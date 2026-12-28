import '../dominio/entrega.dart';

/// Ruta de ejemplo. Clientes y direcciones son inventados.
List<Entrega> rutaDeEjemplo(DateTime ahora) {
  Entrega parada(int n, String cliente, String direccion, String comuna,
          int bultos, int minutos, double x, double y) =>
      Entrega(
        id: 'RS-${1040 + n}',
        orden: n,
        cliente: cliente,
        direccion: direccion,
        comuna: comuna,
        bultos: bultos,
        limite: ahora.add(Duration(minutes: minutos)),
        x: x,
        y: y,
      );

  return [
    parada(
        1, 'Ferretería El Roble', 'Los Aromos 1840', 'Maipú', 3, -12, .10, .78),
    parada(2, 'Café Nómada', 'Pasaje Norte 212', 'Maipú', 1, 8, .24, .78),
    parada(3, 'Laura Pizarro', 'El Bosque 655, dpto. 41', 'Cerrillos', 1, 25,
        .24, .48),
    parada(
        4, 'Óptica Visión Sur', 'Gran Vía 3307', 'San Miguel', 2, 45, .44, .48),
    parada(5, 'Librería Punto y Coma', 'Los Copihues 98', 'San Miguel', 4, 70,
        .44, .20),
    parada(
        6, 'Tomás Herrera', 'Diagonal Oriente 1420', 'Ñuñoa', 1, 95, .66, .20),
    parada(7, 'Minimarket La Esquina', 'Las Encinas 2050', 'Ñuñoa', 6, 120, .66,
        .58),
    parada(8, 'Estudio Cuatro Muros', 'Parque Central 77', 'Macul', 2, 150, .90,
        .58),
  ];
}
