### Aviso
Fork de [PC-Cartridge-System](https://github.com/LewdM3at/PC-Cartridge-System). 
Este proyecto es una modificación personal a la medida. Está pensado para SteamOS probado sólo en SteamDeck.

**Se removió el sistema de confianza de scripts para lanzar y crear cartuchos rápidamente. Ideal si sólo tú tienes acceso a tu dispositivo o no tienes pensado que cualquiera pueda introducir medios removibles en tu SteamDeck/OS<br>**

**Úsalo bajo tu propia responsabilidad**




# SteamDeck/OS Game Cartridge System

<img width="576" height="544" src="./assets/cartridges.png" />
<br>

Cartuchos físicos para tus juegos de Steam utilizando medios removibles. Este proyecto está pensado para usar memorias micro SD en cartuchos impresos en 3D pero debería funcionar en otro tipo de medio.

Convierte tus juegos digitales de Steam en algo que se sienta físico: inserta un cartucho y tu PC lo detectará automáticamente e iniciará el juego o la acción configurada.

Cada cartucho es un dispositivo de almacenamiento sencillo que contiene un pequeño script de inicio. Al insertarlo, el sistema detecta el cartucho y ejecuta el archivo de script de la unidad.

Por defecto el script de creación de cartuchos crea un script en la unidad removible (launch.sh) y te permite seleccionar que juego (si hay más de uno) autoarrancará al insertarlo.

## Inicio rápido

### Instalar servicios y scripts
<img width="639" height="300" src="./assets/scriptmenu.png" />
<br>

1. Ingresa a la carpeta dónde deseas descargar los scripts, de preferencia y para los siguientes ejemplos `/home/deck/`
2. Clona el repositorio con `git clone https://github.com/Nightggan/Steam-Deck-OS-Cartridge-System.git`
3. Ejecuta el script con `sh /home/deck/Steam-Deck-OS-Cartridge-System/cartridge-linux.sh` (Reemplaza la ruta de ser necesario).
4. Selecciona la opción `1`. Se te pedirá la clave del usuario `deck` que debes haber configurado previamente con `passwd`.

### Crear un cartucho nuevo
Esto se debe realizar con cada cartucho que quieras crear:
1. Inserta la memoria micro SD en tu Steam Deck / SteamOS
2. Formatea la unidad para poder usarla
3. Instala el juego de tu preferencia en la nueva unidad:<br>
Steam creará la estructura de carpetas y archivos que luego el script leerá para arrancar el juego.
4. Ejecuta el script con `sh /home/deck/Steam-Deck-OS-Cartridge-System/cartridge-linux.sh` (Reemplaza la ruta de ser necesario).
5. Selecciona la opción 3.

### Detalles del script
**Instalación**<br>
Selecciona la opción 1.<br>
El instalador instalará la regla udev, el servicio systemd y el helper del lanzador necesarios.

**Desinstalación**<br>
Selecciona la opción 2.<br>
Esto eliminará todo, incluidos los archivos de configuración y la lista de scripts de confianza.

**Crear un nuevo cartucho:**<br>
Selecciona la opción 3.<br>
Esto detectará los medios removibles conectados buscando cualquiera que contenga una carpeta `steamapps` con archivos `appmanifest` en el interior. Luego leerá en ellos los juegos instalados y te solicitará seleccionar cuál quieres que se auto-ejectute. Finalmente copiará el archivo launch.sh en la raíz de la unidad removible seleccionada.

## Cómo funciona

Cada cartucho contiene un script de inicio (launch.sh) que será ejecutado por los helpers.

### Archivos y scripts

- **Regla udev**<br>
La regla udev detecta cuándo se conecta una nueva partición de almacenamiento.<br>
Su única función es notificar a systemd de que se puede haber insertado un cartucho de juegos.<br>
No ejecuta el cartucho directamente.<br>

- **Servicio systemd**<br>
Se utiliza un servicio de plantilla de systemd para gestionar el inicio de los cartuchos.<br>
La plantilla permite que el mismo servicio funcione con cualquier dispositivo insertado.<br>
El servicio inicia el helper del lanzador y le pasa el nombre del dispositivo detectado.<br>

- **cartridge-launcher-helper**<br>
El script helper espera a que el entorno de escritorio monte la unidad y, a continuación, busca `launch.sh` en la raíz del cartucho.<br>
Si lo encuentra, ejecuta el script.<br><br>

### Estructura básica del cartucho

**/Unidad**<br>
└── launch.sh<br>
└── steamapps<br>
└──── appmanifest_xxxxxx.acf<br>
└──── common<br>

