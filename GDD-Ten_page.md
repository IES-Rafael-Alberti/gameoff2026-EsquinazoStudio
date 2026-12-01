# Dungeon Stacker Desing Document
### Por Carlos Borrego Fajardo, José Carmona Rodríguez, Gonzalo Casas Rey, Rubén Gómez Bellido y Eduardo Pacheco Soto para la Game Off 2026

## Introducción
### Resumen del juego
Dungeon Stacker es un juego que mezcla puzle de colocación de piezas y la exploración de un dungeon crawler para que el jugador se coloque las piezas generando su propia mazmorra.

### Inspiración
Utilizando la temática de la Game Off (**SHIFT**) como base, partimos de la idea de cambiar entre dos mecánicas de juegos completamente distintas; siendo la primera el Tetris, junto a juegos de mazmorras, como The Legend of Zelda o The Binding of Isaac, hemos creado una mezcla interesante donde utilizamos un tablero de Tetris para que el jugador genere su propia mazmorra explorable.
  <div align="center">
    <table>
    <tr>
      <td>Tetris</td>
      <td>The Legend of Zelda</td>
      <td>The Binding of Isaac</td>
    </tr>
    <tr>
      <td><img width="256" height="224" alt="tetris" src="https://github.com/user-attachments/assets/091c2222-19d9-4c14-98d9-cb67ffae9b3e" />
  </td>
      <td><img width="256" height="224" alt="zelda" src="https://github.com/user-attachments/assets/6224b8fa-1109-4c21-a577-64b04e245306" />
  </td>
      <td><img width="256" height="224" alt="isaac" src="https://github.com/user-attachments/assets/3312d58b-79b6-454f-9d6c-d428c2a50f6d" />
  </td>
    </tr>
  </table>
</div>

### Experiencia del Jugador
A través de los cinco niveles, el jugador deberá experimentar con las mecánicas de colocación de bloques del conocidísimo juego Tetris, para crear una mazmorra explorable donde se podrán encontrar desafíos de puzles, combate y piezas de recompensa para seguir creando la mazmorra.

### Plataforma
Se va a desarrollar para dos plataformas: PC y web. El formato web es necesario para publicarlo en itch.io y, dado que el objetivo final es poner el juego en Steam, es necesario desarrollar ambas versiones.

### Sotware de Desarrollo
  + Godot v4.7
  + Krita
  + Git
    
### Género
  El juego mezcla el genero de **Puzzle** con un **Dungeon crawler.**
  
### Público objetivo
El principal público objetivo son los desarrolladores de la Game Off. Además, apuntamos a los entusiastas de los juegos de puzle y a aquellos a los que les gusten los juegos de mazmorras con un toque distintivo.

## Concept
### Jugabilidad
La jugabilidad parte de la mezcla de la mecánica de puzle creando la mazmorra y el modo de exploración de mazmorras. El jugador podrá colocar las piezas haciendo el camino para llegar al lugar deseado. La temática de cambio propuesta en la jam se profundiza con la obtención de las piezas dentro de la mazmorra, limitando la cantidad de piezas que puedes colocar y forzándote a cambiar de modo de juego para obtener mas piezas y completar el nivel. Una vez dentro de la mazmorra el jugador podrá encontrar las mecánicas típicas de un dungeon crawler, tal como atacar a enemigos, puzles que resolver, objetos para curarse, etc...

### Interpretación de la temática
La temática, **Shift**, se ha incorporado al juego en el diseño del mismo, las dos mecánicas completamente distintas, una de colocación de bloques y otra de exploración de mazmorras, a través de la obtención de los bloques dentro de la mazmorra, fuerzan al jugador a cambiar de modo de juego.

### Mecánicas principales
+ **Conseguir Piezas:** El jugador explorará la mazmorra para encontrar piezas. Estas podran ser obtenidas de diversas formas, ya sea a través de cofres o matando enemigos.
+ **Colocar Piezas:** Las piezas caerán de arriba hasta abajo con el tiempo y el jugador deberá colocarlas donde quiera. Esto además lleva las siguientes submecanicas.
  - **Movimiento de piezas:** Las piezas se podran mover de izquierda a derecha.
  - **Rotación de piezas:** Las piezas se podrán rotar en sentido horario y antihorario.
  - **Eliminación de fila:** Si el jugador llena todas las casillas de la fila, esa fila será eliminada y el resto de piezas caerán hacia abajo.
+ **Objetivos:** Objetivos extras en el mapa para dificultar los niveles.
  - **Puntos de referencia:** Punto por los que hay pasar por el mapa para lograr abrir la puerta final.
  - **Puertas con llaves:** Puertas que se abren al obtener llaves.
  - **Puertas de enemigos:** Puertas que se abre solo si el jugador derrota a cierta cantidad de enemigos.
+ **Tipo de piezas:** Las piezas que se colocan tienen variedad de tipos
  - **Piezas normales:** Cada parte de la pieza tendrá asignada distintos tipos de habitaciones y se podran conectar desde todas direcciones.
  - **Piezas direccionales:** Cada parte de la pieza tendrá asignada distintos tipos de habitaciones y solo se podran conectar en la dirección que se marquen.
  - **Piezas sin rotación:** Cada parte de la pieza tendrá asignada distintos tipos de habitaciones, pero tendrá bloqueada la rotación
  - **Pieza bloqueada:** Las partes de la pieza no tendrán asignadas habitaciones y no será accesible.
+ **Modificación de tablero:** El tablero puede presentar diversas modificaciones, como por ejemplo, un nivel donde no se puedan rotar las piezas o tableros en horizontal.
+ **Habitaciones:** Cada sección de las piezas tendrá una habitación de la cual hay distintas posibilidades.
  - **Habitaciones de combate:** El jugador tendrá que pelear contra enemigos.
  - **Habitaciones de desafío:** El jugador encontrará un puzle que debe resolver.
  - **Habitaciones de Tesoro:** El jugador encontrará un cofre con piezas.
  - **Habitaciones vacías:** El jugador encontrara una habitación que puede cruzar directamente.
  - **Habitaciones de Sanación:** El jugador encontrará algo que le curará.
+ **Vida:** El jugador tendrá vida, que se reducirá con los ataques enemigos y las trampas. También habrá habitaciones que te permitiran aumentar la vida.
+ **Ataque:** El jugador podrá atacar a los enemigos que halla en la habitación.

### Mecánicas secundarias

+ **Mezcla de habitaciones:** Se podrá encontrar habitaciones que incluyan varios tipos, como una habitación de combate y tesoro.
+ **Puzles**: Algunas habitaciones de desafío tendrán puzles a resolver.
## Arte

Para el arte se empleará un estilo de dibujo hecho a mano con distintos estilos y paletas de colores en función de la zona, según la sala la paleta de colores será más oscuro o más claro con colores cálidos o frios.
Cuenta con colores llamativos y muy intuitivo para resolver los puzles que se encuentren  por las salas.

<img width="256" height="224" alt="Trampa" src="https://github.com/user-attachments/assets/e1ad97ca-2364-4487-80d0-9f73935e5250" />
<img width="256" height="224" alt="Concept Dungeon Stacker" src="https://github.com/user-attachments/assets/d6488cc4-31ad-4601-aada-ac72d564695f" />
<img width="256" height="224" alt="Rey" src="https://github.com/user-attachments/assets/881a8203-757c-4024-a8ed-c7054701fcba" />


### Temática

El tablero y decoraciones bases cuentan con una temática medieval, usando la misma en el primer nivel. A medida que se avanza se añades salas de distintas eras como futuristas o de la era de hielo. Cada sala con su época respectiva cuenta con características ajustadas a esa época como los enemigos, trampas, escenarios, puzles, etc.

## Audio

El apartado de audio de Dungeon Stacker se compone de dos elementos principales: la música y los efectos de sonido. Ambos tienen como objetivo complementar la experiencia visual y jugable, aportando una mayor inmersión y ayudando a transmitir las distintas situaciones que se producen durante la partida.

El sonido tiene un papel importante a la hora de acompañar las acciones del jugador, reforzar las interacciones con los elementos del escenario y contribuir a la ambientación de las diferentes zonas de la mazmorra.

### Música

La música del juego ha sido compuesta y creada íntegramente por los integrantes del grupo, por lo que se trata de contenido original desarrollado específicamente para Dungeon Stacker.

La banda sonora tiene como objetivo acompañar al jugador durante las distintas fases de la partida, ayudando a establecer la ambientación y el tono de cada situación. Se busca que la música encaje con la temática del juego, que combina elementos de puzles y exploración de mazmorras, de manera que no interfiera con la experiencia de juego, sino que la complemente.

Además, la música sirve como elemento de apoyo para reforzar la identidad del juego y diferenciarlo de otros títulos, al contar con composiciones propias en lugar de depender exclusivamente de bandas sonoras externas.

Al tratarse de música creada por el propio equipo, se dispone de mayor libertad para adaptarla a las necesidades del juego, pudiendo ajustar su duración, estructura o características según los momentos en los que se utilice.

### Efectos de Sonido

Los efectos de sonido utilizados en Dungeon Stacker proceden de una carpeta de recursos de acceso público que ha sido conseguida por uno de los integrantes del grupo. Estos recursos se han incorporado al proyecto para acompañar las diferentes acciones, interacciones y acontecimientos que tienen lugar durante la partida.

Su función principal es proporcionar una respuesta auditiva a las acciones del jugador, haciendo que las interacciones resulten más claras y satisfactorias. De esta manera, los efectos de sonido complementan la información visual y ayudan a transmitir lo que está sucediendo en cada momento.

Los efectos de sonido se utilizan para representar diferentes situaciones del juego, entre las que se encuentran:

- **Acciones del jugador:** sonidos que acompañan las distintas acciones realizadas durante la partida, como los movimientos, ataques e interacciones.
- **Modo de creación de mazmorras:** efectos asociados a la manipulación de las piezas, como su movimiento, rotación, colocación y eliminación de filas.
- **Combate:** sonidos relacionados con los enfrentamientos contra los enemigos y las acciones que se producen durante estos.
- **Interacciones con objetos:** efectos que acompañan la recogida de objetos, la apertura de cofres y la obtención de elementos importantes para avanzar.
- **Elementos del escenario:** sonidos asociados a las puertas, trampas y otros elementos interactivos que el jugador puede encontrar durante la exploración.
- **Puzles y desafíos:** efectos que acompañan las interacciones y acontecimientos relacionados con la resolución de los diferentes desafíos de las mazmorras.

La selección de estos efectos busca que cada acción tenga una respuesta sonora reconocible y que exista coherencia entre el sonido, la acción realizada y el contexto en el que se produce.

En conjunto, la música original y los efectos de sonido obtenidos de recursos externos permiten construir el apartado sonoro de Dungeon Stacker, complementando su apartado artístico y reforzando la experiencia de juego.
## Experiencia de Juego
### UI

La interfaz de usuario (UI) de Dungeon Stacker tiene como objetivo mostrar al jugador toda la información necesaria para comprender su situación durante la partida y facilitar la interacción con las diferentes mecánicas del juego.

Debido a que Dungeon Stacker combina dos modos de juego distintos, uno basado en la colocación de piezas y otro centrado en la exploración de mazmorras, la interfaz debe adaptarse a las necesidades de cada uno. De esta manera, se busca que el jugador pueda identificar rápidamente la información más importante en cada momento sin que los elementos visuales interfieran con la jugabilidad.

La interfaz cuenta con los siguientes elementos principales:

- **Cantidad de piezas:** Muestra el número de piezas disponibles que tiene el jugador para construir y ampliar la mazmorra. Este indicador resulta especialmente importante durante el modo de creación, ya que permite conocer los recursos disponibles y planificar la colocación de nuevas piezas.

- **Vida del jugador:** Representa la salud actual del personaje mediante un indicador visual. Permite conocer el estado del jugador durante la exploración y los combates, así como identificar cuándo se encuentra en una situación de peligro. Este elemento es importante para gestionar los enfrentamientos contra enemigos y evitar los daños producidos por las trampas.

- **Minimapa:** Muestra una representación reducida de la estructura de la mazmorra que el jugador ha ido creando. Su función es facilitar la orientación y permitir que el jugador conozca la distribución de las habitaciones y los caminos disponibles. Este elemento cobra especial importancia durante la exploración, ya que ayuda a comprender la disposición del escenario y planificar los desplazamientos.

- **Llave:** Se muestra un indicador que permite saber si el jugador posee una llave. Este elemento resulta útil para identificar si se dispone del objeto necesario para abrir las puertas que requieren una llave y continuar avanzando por la mazmorra.

La distribución de estos elementos busca mantener la información organizada y accesible, evitando sobrecargar la pantalla con indicadores innecesarios. Se pretende que los elementos más importantes sean fácilmente reconocibles y que el jugador pueda consultarlos sin perder de vista la acción principal.

Además, al contar con dos modos de juego con mecánicas diferentes, la interfaz debe proporcionar la información adecuada en función del contexto. Durante la creación de la mazmorra, se da mayor importancia a la información relacionada con las piezas disponibles y su colocación, mientras que durante la exploración cobran mayor relevancia la vida del personaje, el minimapa y los objetos necesarios para avanzar.

En cuanto al apartado visual, la interfaz seguirá una estética coherente con la dirección artística del juego, manteniendo la temática de fantasía y mazmorras. Se busca que los elementos de la UI se integren con el estilo gráfico general, utilizando recursos visuales claros e intuitivos que permitan identificar rápidamente la información que representan.

*Captura de la interfaz del juego:*

<img width="1277" height="717" alt="Captura de pantalla 2026-12-01 102018" src="https://github.com/user-attachments/assets/9dd50ca7-1dbe-468c-9616-9b3a3442bd41" />

### Controles
El juego posee dos sets de controles, uno para el modo de creación de la mazmorra y otro para el modo de exploración. En la tabla a continuación se muestran los controles para ambas versiones
<div align="center">
  <table>
    <tbody>
      <tr>
        <td colspan="4" align="center"><strong>⚒️ Modo de creación de mazmorras</strong></td>
      </tr>
      <tr>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">ACCIÓN</th>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">⌨️ TECLADO</th>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">🎮 MANDO</th>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">📱 MÓVIL</th>
      </tr>
      <tr>
        <td>Movimiento hacia la izquierda</td>
        <td>A</td>
        <td>Joystick izquierdo</td>
        <td>Cruzeta izquierda</td>
      </tr>
      <tr>
        <td>Movimiento hacia la derecha</td>
        <td>D</td>
        <td>Joystick derecho</td>
        <td>Cruzeta derecha</td>
      </tr>
      <tr>
        <td>Rotación horaria</td>
        <td>R</td>
        <td>R1</td>
        <td>Giro a la derecha</td>
      </tr>
      <tr>
        <td>Rotación antihoraria</td>
        <td>Q</td>
        <td>L1</td>
        <td>Giro a la izquierda</td>
      </tr>
      <tr>
        <td>Caída rápida</td>
        <td>S</td>
        <td>Joystick abajo</td>
        <td>Cruzeta abajo</td>
      </tr>
      <tr>
        <td>Cambiar de modo</td>
        <td>Shift izquierdo</td>
        <td>Cuadrado</td>
        <td>Shift</td>
      </tr>
    </tbody>
  </table>
</div>

<div align="center">
  <table>
    <tbody>
      <tr>
        <td colspan="4" align="center"><strong>🗺️ Modo de exploración de mazmorras</strong></td>
      </tr>
      <tr>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">ACCIÓN</th>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">⌨️ TECLADO</th>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">🎮 MANDO</th>
        <th bgcolor="#343a40" style="color: white; padding: 14px; font-size: 16px;">📱 MÓVIL</th>
      </tr>
      <tr>
        <td>Movimiento hacia arriba</td>
        <td>W</td>
        <td>Joystick arriba</td>
        <td>Cruzeta arriba</td>
      </tr>
      <tr>
        <td>Movimiento hacia abajo</td>
        <td>S</td>
        <td>Joystick abajo</td>
        <td>Cruzeta abajo</td>
      </tr>
      <tr>
        <td>Movimiento hacia la izquierda</td>
        <td>A</td>
        <td>Joystick izquierdo</td>
        <td>Cruzeta izquierda</td>
      </tr>
      <tr>
        <td>Movimiento hacia la derecha</td>
        <td>D</td>
        <td>Joystick derecho</td>
        <td>Cruzeta derecha</td>
      </tr>
      <tr>
        <td>Ataque</td>
        <td>Clic izquierdo</td>
        <td>Cuadrado</td>
        <td>A</td>
      </tr>
      <tr>
        <td>Cambiar de modo</td>
        <td>Shift izquierdo</td>
        <td>Cuadrado</td>
        <td>Shift</td>
      </tr>
    </tbody>
  </table>
</div>
