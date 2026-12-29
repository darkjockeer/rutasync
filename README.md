# RutaSync

[![CI/CD](https://github.com/darkjockeer/rutasync/actions/workflows/ci.yml/badge.svg)](https://github.com/darkjockeer/rutasync/actions/workflows/ci.yml)

App de entregas en terreno que sigue funcionando sin internet. El repartidor registra aunque no tenga señal y todo se sincroniza solo cuando vuelve.

**[Abrir la demo](https://darkjockeer.github.io/rutasync/)** (no hay que instalar nada)

![El repartidor sigue registrando sin señal mientras el panel del supervisor no recibe nada](docs/sin-senal.png)

## Pruébala en un minuto

1. Presiona **Cortar señal**.
2. En el teléfono, presiona **Registrar entrega**: escanea el paquete, tómale una foto, escribe quién recibe, firma y confirma.
3. Mira el panel: el supervisor todavía no sabe nada.
4. Presiona **Reconectar** y mira cómo llega todo, en orden.

Si prefieres mirar, **Ver demo** hace el recorrido completo y además provoca un conflicto.

## El problema

En terreno la señal se corta: subterráneos, bodegas, caminos rurales. Si la app depende de la conexión, el repartidor espera, anota en papel o pierde el registro. Aquí el teléfono guarda primero y avisa después.

## Cómo está hecha

```mermaid
flowchart LR
  P[Pantallas] -->|eventos| B[BLoC / Cubit]
  B --> R[Repositorio]
  R -->|1. guarda| L[(Teléfono)]
  R -->|2. encola| C[Cola de cambios]
  C -->|3. envía al haber señal| A[Servidor]
  A -->|ruta actualizada| R
```

| Carpeta | Qué contiene |
|---|---|
| `lib/dominio` | Entidades y contratos. No depende de pantallas ni de almacenamiento. |
| `lib/datos` | Repositorio, cola de sincronización, almacenamiento y servidor simulado. |
| `lib/presentacion` | Pantallas, BLoC y Cubit. |
| `test` | Pruebas de sincronización, de BLoC y de interfaz. |

El corazón del proyecto es [`entregas_repositorio_local.dart`](lib/datos/entregas_repositorio_local.dart).

## Decisiones técnicas

- **Guardar primero en el teléfono.** La pantalla responde al instante, con o sin señal.
- **La cola queda en el dispositivo.** Si se cierra la app, los cambios pendientes siguen ahí.
- **Identificador único por operación.** Si un envío se repite, el servidor lo reconoce y no lo aplica dos veces.
- **Conflictos por versión.** Si el supervisor cancela una parada que ya se entregó sin señal, se conserva lo que pasó en terreno y queda marcada para revisión humana.
- **Reintentos con espera creciente.** Si el servidor falla, no se lo satura.
- **BLoC para la ruta y Cubit para lo simple.** Las pantallas no saben si hay internet.

![Después de reconectar, el tramo hecho sin señal queda en amarillo y cada parada llega con su foto](docs/sincronizado.png)

## Qué es simulado

Es un proyecto demostrativo. El servidor, la conexión, la cámara y la lectura del código de barras están simulados dentro de la app. Los clientes y las direcciones son inventados, así que los puntos del mapa son aproximados; las calles y los edificios son reales. Los contratos de [`contratos.dart`](lib/dominio/contratos.dart) permiten reemplazarlos por una API real, el estado de red del teléfono y la cámara sin tocar las pantallas.

## Ejecutarla

Necesitas Flutter 3.50 o superior.

```bash
flutter pub get
flutter run -d chrome
flutter test
```

Cada cambio en `main` pasa por formato, análisis y pruebas. Si todo está bien, se publica la demo y se genera el APK de Android.

## Créditos

- Mapas: [OpenFreeMap](https://openfreemap.org), © [OpenMapTiles](https://www.openmaptiles.org), datos de [OpenStreetMap](https://www.openstreetmap.org/copyright).
- Fotografías: Unsplash. El detalle está en [CREDITOS.txt](assets/CREDITOS.txt).
- Tipografía: Barlow, de Jeremy Tribby, con licencia [SIL Open Font License](assets/fuentes/OFL.txt).
