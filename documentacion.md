# Proyecto SysOps: Infraestructura y Resiliencia

## Misión: Preparar un entorno de servidor web en producción optimizado y auditado

### Fase 1: Preparación del Almacenamiento y Optimización

Para ampliar la capacidad de almacenamiento del servidor `UbuntuServer-Tiozeio` en **Oracle VirtualBox** y aislar los datos de las aplicaciones web respecto al disco principal del sistema operativo (`/dev/sda2` de 50 GB), se añadieron **dos discos duros virtuales adicionales de 5 GB cada uno** (`/dev/sdb` y `/dev/sdc`).

- **Tabla de particiones (GPT):** Se inicializaron ambos discos empleando el estándar **GPT (GUID Partition Table)** mediante la utilidad **GParted**, superando las limitaciones de MBR y garantizando mayor compatibilidad y resiliencia frente a corrupción de particiones.
- **Sistema de archivos (`ext4`):** Se formatearon las particiones bajo **ext4**, el estándar en servidores Linux de producción por su estabilidad, bajo consumo de recursos y soporte de *journaling* (que protege la integridad de los datos ante cortes eléctricos o fallos inesperados).
- **Identificación mediante UUID:** Se ejecutó el comando `sudo blkid` para obtener los identificadores únicos universales (**UUID**) de cada partición y evitar fallos de montaje si cambia el orden de detección de los dispositivos en el arranque.

**Inicialización y obtención de UUID:** Se prepararon las particiones en GParted y se consultaron sus identificadores y sistemas de archivos desde la terminal con `sudo blkid`.

![Obtener UUID de discos con blkid](imgs/obtener_uuid_discos_blkid.jpg)

**Creación de puntos de montaje y configuración permanente (`/etc/fstab`):** Para asegurar que ambos discos se monten automáticamente al iniciar el servidor en las rutas de despliegue web, se crearon los directorios `/var/www/html/disco1` y `/var/www/html/disco2` mediante `sudo mkdir -p`, verificando la estructura de bloques con `lsblk -f`. Posteriormente, se editó el fichero `/etc/fstab` con `sudo nano /etc/fstab` añadiendo las entradas correspondientes en formato `ext4` con opciones `defaults`.

![Crear puntos de montaje y verificar con lsblk](imgs/crear_puntos_montaje_y_lsblk.jpg)

![Configuración de montaje automático en fstab](imgs/configuracion_montaje_automatico_fstab.jpg)

**Mantenimiento SSD (`fstrim`):** Dado que el almacenamiento virtualizado reside sobre unidades de estado sólido (SSD), se habilitó e inició el temporizador semanal de `systemd` mediante `sudo systemctl enable --now fstrim.timer` y se comprobó su estado activo con `systemctl status fstrim.timer`, permitiendo descartar bloques no utilizados y mantener el rendimiento de escritura a largo plazo.

![Activar servicio fstrim.timer](imgs/activar_servicio_fstrim.png)

**Diagnóstico de almacenamiento y simulación de alerta:** Se ejecutaron `df -h` y `sudo du -sh /var/log` para auditar el estado inicial del espacio en disco. La partición raíz (`/dev/sda2`) presenta un uso del **19%** (8,9 GB ocupados de 50 GB, con 39 GB libres), mientras que `/var/log` ocupa **57 MB**. Si `/var/log` llegara a llenarse al 100%, saturaría la partición raíz (`/`) al compartir el mismo volumen, provocando que los demonios de registro (`rsyslog`, `systemd-journald`) dejen de escribir eventos, que los servicios web o bases de datos fallen al no poder generar archivos temporales o PID, y que el sistema impida nuevos inicios de sesión.

![Comprobar espacio en disco con df y du](imgs/comprobar_espacio_disco_df_du.png)

---

### Fase 2: Auditoría, Limpieza e Instalación de Software

**1. Auditoría inicial del sistema:** Antes de instalar nuevas herramientas, se creó el directorio `~/auditoria` y se generó el archivo `auditoria_inicial.txt` (`~/auditoria/auditoria_inicial.txt`) volcando el inventario completo del estado base del servidor (paquetes instalados con `dpkg -l`, unidades de servicio con `systemctl list-unit-files`, servicios activos con `systemctl list-units --state=running` y paquetes `snap list`), verificando su contenido posteriormente con `nano`.

![Generar auditoría inicial del sistema](imgs/generar_auditoria_inicial_sistema.jpg)

![Revisar auditoría inicial con nano](imgs/revisar_auditoria_inicial_nano.jpg)

**2. Saneamiento (Higiene Digital):** Tras revisar el inventario recogido en `auditoria_inicial.txt` y contrastar los paquetes y servicios activos mediante `dpkg -l | grep -E 'telnet|ftp'` y `systemctl --type=service --state=running`, se identificaron servicios innecesarios para un servidor web en producción que consumen memoria y amplían la superficie de ataque: **`cups` / `cups-browsed`** (gestión de impresión) y **`avahi-daemon`** (descubrimiento de red mDNS/DNS-SD).

Se procedió a su eliminación completa junto con sus archivos de configuración ejecutando `sudo apt purge cups avahi-daemon -y`, y se limpiaron las dependencias huérfanas y la caché de paquetes mediante `sudo apt autoremove --purge -y` y `sudo apt clean`, eliminando 15 paquetes residuales y liberando **198 MB** de espacio en disco.

![Comprobar paquetes telnet/ftp y servicios activos](imgs/comprobar_telnet_ftp_y_servicios.jpg)

![Desinstalar servicios cups y avahi-daemon](imgs/desinstalar_servicios_cups_avahi.png)

![Limpieza de paquetes residuales y caché](imgs/limpieza_paquetes_autoremove_clean.jpg)

**3. Instalación del Stack DAW:** Para dotar al servidor del entorno necesario para desplegar aplicaciones web modernas, se combinaron canales oficiales de instalación tradicional y empaquetamiento aislado:

- **Instalación con gestor nativo (`apt`):** Se utilizó `sudo apt install curl git apache2 -y` para desplegar las herramientas fundamentales de red, control de versiones y el servidor HTTP Apache, asegurando su instalación y configuración inicial en el sistema.
- **Instalación con gestor aislado (`snap`):** Se instaló el entorno de ejecución **Node.js** en su versión LTS actual mediante `sudo snap install node --classic`, aislando el entorno de desarrollo de la base del sistema operativo.
- **Verificación global del entorno:** Se ejecutaron de forma secuencial las peticiones de versión para confirmar que todo el stack está correctamente operativo y disponible en el PATH global:
  - `curl --version` $\rightarrow$ curl 8.18.0
  - `git --version` $\rightarrow$ git 2.53.0
  - `apache2 -v` $\rightarrow$ Apache/2.4.66 (Ubuntu)
  - `node --version` $\rightarrow$ v24.23.0
  - `npm --version` $\rightarrow$ 11.21.3

![Instalación del servidor web y herramientas básicas con apt](imgs/instalacion_herramientas_apt_apache2.jpg)

![Instalación de Node.js mediante snap y verificación del stack](imgs/instalacion_node_snap_y_verificacion_versiones.png)

**4. Verificación de Logs y Rutas Críticas:** Una vez instalado el entorno web y de desarrollo, se auditaron las rutas de registro y operación fundamentales del sistema:

- **Historial de instalación:** Se inspeccionó el log de gestión de paquetes con `sudo tail -n 15 /var/log/apt/history.log`, comprobando el registro detallado de la purga de paquetes innecesarios, la actualización del sistema (`apt upgrade`) y la posterior instalación de `curl`, `git` y `apache2`.
- **Rutas de logs de la aplicación web:** Se localizó y listó el directorio de registros de Apache con `sudo ls -l /var/log/apache2/`, identificando `access.log` (registro de accesos HTTP), `error.log` (registro de errores de operación) y `other_vhosts_access.log`.
- **Ruta del entorno aislado:** Se comprobó con `which node` que el ejecutable de Node.js se encuentra correctamente ubicado en la ruta del entorno aislado Snap: `/snap/bin/node`.
- **Estado del servicio web:** Se verificó mediante `systemctl status apache2` que el servidor web Apache se encuentra cargado, habilitado (`enabled`) para arrancar de forma persistente con el sistema, y en estado **activo (running)**.

![Verificación de logs de instalación, rutas críticas y ubicación de binarios](imgs/verificacion_logs_instalacion_rutas_criticas.png)

![Verificación del estado activo de Apache2 mediante systemctl](imgs/estado_servicio_apache2_systemctl.png)