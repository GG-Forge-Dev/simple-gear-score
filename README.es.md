# SimpleGearScore

[English](README.md)

Addon para WoW Forever (cliente 1.60, Interface 16001), hecho por [GG Forge](https://gg-forge.com/?ref=simplegearscore). En inglés, español y portugués.

Tu GearScore y tu nivel de objeto medio en la ventana de personaje, y los de otros jugadores al pasar el ratón. Nada más: sin ventanas, sonidos ni avisos.

## Uso
- Abre tu ventana de personaje: la línea sale a los pies del personaje, sin tapar las estadísticas. Pasa el ratón por ella para saber desde qué número es bueno para tu nivel.
- Deja el ratón un momento sobre un jugador cercano, fuera de combate, para ver el suyo.
- `/sgs` abre las opciones: quitar cualquiera de las dos cosas o el botón del minimapa.

## Qué significa el color
Compara con llevar piezas de tu mismo nivel en todos los huecos: verde (normal), azul (bueno) o morado (excelente). Gris es menos que todo verde. A nivel 60: normal desde 588, bueno desde 742 y excelente desde 831.

El número sale de la fórmula de siempre, así que es el mismo que ven quienes usan otros addons de GearScore con ella. No mide lo bien que juega alguien ni si las estadísticas le sirven.

## Ligero
No guarda ninguna lista de objetos y no hace nada mientras no abras la ventana de personaje ni apuntes a alguien. Espera a que el ratón se quede quieto antes de pedir el equipo, no compite con la ventana de inspección y recuerda a cada jugador 5 minutos.

## Créditos
Fórmula: GearScore y GearScoreLite, de Mirrikat45. Pesos para Forever comprobados con iLevelPeek Forever, de Efymer (MIT).

## Desarrollo
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Se publica subiendo un tag `vX.Y.Z` (ver `docs/publicar.md`).
