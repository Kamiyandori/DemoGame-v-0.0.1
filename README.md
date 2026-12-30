[README.md](https://github.com/user-attachments/files/37030445/README.md)
# Criaturas

RPG de captura y combate por turnos hecho en Godot 4, con un mundo de estilo HD-2D. Participa en el Torneo de la Cumbre y descubre quién es el mejor entrenador.

> Prototipo en desarrollo. El arte es provisional.

## Qué incluye

- 10 criaturas, una por tipo, con tres fases evolutivas (niveles 20 y 45) y doble tipo en la última
- Combates por turnos en 3D con equipos de hasta 3 criaturas
- Habilidades, naturalezas, IVs, EVs y objetos equipables
- Estados: quemado, envenenado, paralizado, dormido y congelado
- Captura (hasta 10 criaturas), almacén y Criaturadex
- Dos zonas, seis entrenadores y vecinos con consejos
- Centro de curación, tienda y mochila
- Autoguardado y 3 ranuras de partida
- Teclado, ratón y mando de Xbox

## Cómo ejecutarlo

1. Instala [Godot 4](https://godotengine.org).
2. Descarga o clona este repositorio.
3. En Godot, pulsa **Importar** y elige `project.godot`.
4. Pulsa **F5**.

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | Flechas o WASD | Stick o cruceta |
| Aceptar e interactuar | Z, E, Espacio o Enter | A |
| Volver o cerrar | X o Esc | B |
| Menú | X o Esc | Y, X o Start |
| Música | M | View |

## Estructura

| Archivo | Contenido |
|---|---|
| `datos.gd` | Criaturas, movimientos, tipos, objetos, entrenadores y ritmo de XP |
| `criatura.gd` | Estadísticas, ataques, estados y evolución |
| `combate.gd` | Turnos e inteligencia del rival |
| `escena_combate.gd` | Escenario 3D de los combates |
| `juego.gd` | Mapas, movimiento, diálogos y torneo |
| `mundo.gd` | Escenario HD-2D |
| `menus.gd` | Menús, tienda, almacén y guardado |
| `partida.gd` | Datos de la partida |
| `sprites.gd` | Dibujos de criaturas, personajes y objetos |
| `musica/` | Música y efectos de sonido |

## Pendiente

- Arte definitivo
- Pantalla de título y opciones
- Quitar el modo prueba del menú
- Equilibrar la dificultad con jugadores reales

## Derechos

Todos los derechos reservados.
