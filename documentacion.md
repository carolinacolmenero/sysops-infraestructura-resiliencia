# Proyecto SysOps: Infraestructura y Resiliencia

## Misión: Preparar un entorno de servidor web en producción optimizado y auditado

### Fase 1: Preparación del Almacenamiento y Optimización

Para ampliar la capacidad del servidor `UbuntuServer-Tiozeio` en **Oracle VirtualBox** y separar los archivos de las aplicaciones web del disco principal del sistema (`/dev/sda2` de 50 GB), se añadieron **dos discos duros virtuales de 5 GB cada uno** (`/dev/sdb` y `/dev/sdc`).

![Creación de discos virtuales en VirtualBox](imgs/creacionDiscos.webp)

- **Tabla de particiones (GPT):** Se inicializaron ambos discos con el estándar **GPT** desde **GParted**, evitando las limitaciones de MBR y asegurando mayor compatibilidad y protección frente a fallos en la tabla de particiones.
- **Sistema de archivos (`ext4`):** Se formatearon las particiones en **ext4**, una opción muy estable y ligera para servidores Linux que incluye *journaling* para evitar pérdida de datos si hay cortes de luz o reinicios bruscos.
- **Identificación mediante UUID:** Se usó `sudo blkid` para sacar los identificadores únicos (**UUID**) de cada partición y así evitar problemas si cambia el orden en que el sistema detecta los discos al arrancar.

**1. Inicialización y particionado:** Se crearon las tablas de particiones GPT y se formatearon ambos discos en `ext4` desde GParted.

![Creación de particiones en GParted](imgs/1/1.1/creacionParticiones.png)

![Confirmación de particiones creadas](imgs/1/1.1/creacionParticiones2.png)

**2. Puntos de montaje y configuración permanente (`/etc/fstab`):** Para que ambos discos se monten solos cada vez que arranque el servidor, se crearon las carpetas `/var/www/html/disco1` y `/var/www/html/disco2` con `sudo mkdir -p`. Luego se revisó la estructura con `lsblk -f`, se obtuvieron los UUID con `sudo blkid` y se añadieron las dos líneas correspondientes en `/etc/fstab` usando `sudo nano /etc/fstab` con formato `ext4` y opciones `defaults`.

![Crear puntos de montaje y verificar con lsblk](imgs/1/1.2/crear_puntos_montaje_y_lsblk.png)

![Obtener UUID de discos con blkid](imgs/1/1.2/obtener_uuid_discos_blkid.png)

![Configuración de montaje automático en fstab](imgs/1/1.2/edicion_etc_fstab.png)

**3. Mantenimiento SSD (`fstrim`):** Como los discos virtuales corren sobre almacenamiento SSD, se activó el temporizador semanal de `systemd` con `sudo systemctl enable --now fstrim.timer` y se comprobó con `systemctl status fstrim.timer`. De este modo el sistema libera los bloques que ya no se usan y mantiene una buena velocidad de escritura con el tiempo.

![Activar servicio fstrim.timer](imgs/1/1.3/activar_servicio_fstrim.png)

**4. Diagnóstico de almacenamiento y simulación de alerta:** Se ejecutaron `df -h` y `sudo du -sh /var/log` para revisar el espacio disponible. La partición raíz (`/dev/sda2`) está al **19%** de uso (8,9 GB ocupados de 50 GB, con 39 GB libres) y la carpeta `/var/log` ocupa **57 MB**. Si `/var/log` llegara a llenarse al 100%, dejaría sin espacio a toda la partición raíz (`/`) al compartir el mismo volumen. Eso haría que el sistema deje de guardar registros, que servicios como Apache o las bases de datos fallen al no poder crear archivos temporales y que incluso se bloquee el inicio de sesión.

![Comprobar espacio en disco con df y du](imgs/1/1.4/comprobar_espacio_disco_df_du.png)

---

### Fase 2: Auditoría, Limpieza e Instalación de Software

**1. Auditoría inicial del sistema:** Antes de tocar nada ni instalar programas nuevos, se creó la carpeta `~/auditoria` y se guardó en `auditoria_inicial.txt` (`~/auditoria/auditoria_inicial.txt`) una foto completa del estado inicial del servidor: paquetes instalados (`dpkg -l`), servicios configurados (`systemctl list-unit-files`), servicios en marcha (`systemctl list-units --state=running`) y paquetes Snap (`snap list`). Después se abrió con `nano` para revisar que todo se hubiera guardado bien.

![Generar auditoría inicial del sistema](imgs/2/2.1/generar_auditoria_inicial_sistema.png)

![Revisar auditoría inicial con nano](imgs/2/2.1/revisar_auditoria_inicial_nano.png)

**2. Saneamiento (Higiene Digital):** Revisando el inventario de `auditoria_inicial.txt` y comprobando los servicios activos con `dpkg -l | grep -E 'telnet|ftp'` y `systemctl --type=service --state=running`, se detectaron dos servicios que no tienen sentido en un servidor web y solo gastan recursos o abren posibles brechas: **`cups` / `cups-browsed`** (gestión de impresoras) y **`avahi-daemon`** (descubrimiento de dispositivos en red local).

Se desinstalaron por completo junto con sus archivos de configuración usando `sudo apt purge cups avahi-daemon -y`. Después se limpiaron las dependencias sobrantes y la caché de paquetes con `sudo apt autoremove --purge -y` y `sudo apt clean`, eliminando 15 paquetes residuales y recuperando **198 MB** de espacio.

![Comprobar paquetes telnet/ftp y servicios activos](imgs/2/2.2/comprobar_telnet_ftp_y_servicios.png)

![Desinstalar servicios cups y avahi-daemon](imgs/2/2.2/desinstalar_servicios_cups_avahi.png)

![Limpieza de paquetes residuales y caché](imgs/2/2.2/limpieza_paquetes_autoremove_clean.png)

**3. Instalación del Stack DAW:** Para dejar listo el entorno de desarrollo y despliegue web se combinaron el gestor de paquetes tradicional del sistema con paquetes aislados:

- **Con el gestor nativo (`apt`):** Se ejecutó `sudo apt install curl git apache2 -y` para instalar `curl`, `git` y el servidor web **Apache**.
- **Con el gestor aislado (`snap`):** Se instaló **Node.js** en su versión LTS mediante `sudo snap install node --classic`, manteniendo el entorno de ejecución separado de las librerías base del sistema.
- **Comprobación de versiones:** Se revisó cada herramienta en la terminal para confirmar que todo había quedado bien instalado y accesible:
  - `curl --version` $\rightarrow$ curl 8.18.0
  - `git --version` $\rightarrow$ git 2.53.0
  - `apache2 -v` $\rightarrow$ Apache/2.4.66 (Ubuntu)
  - `node --version` $\rightarrow$ v24.23.0
  - `npm --version` $\rightarrow$ 11.21.3

![Instalación del servidor web y herramientas básicas con apt](imgs/2/2.3/instalacion_herramientas_apt_apache2.png)

![Instalación de Node.js mediante snap y verificación del stack](imgs/2/2.3/instalacion_node_snap_y_verificacion_versiones.png)

**4. Verificación de Logs y Rutas Críticas:** Con el entorno ya montado, se comprobaron las rutas principales donde el sistema y los servicios guardan sus registros y archivos:

- **Historial de paquetes:** Con `sudo tail -n 15 /var/log/apt/history.log` se verificó que quedaran registradas tanto la eliminación de paquetes innecesarios como la actualización e instalación de `curl`, `git` y `apache2`.
- **Logs del servidor web:** Se revisó la carpeta `/var/log/apache2/` con `sudo ls -l /var/log/apache2/`, localizando los ficheros `access.log` (peticiones web) y `error.log` (errores del servidor).
- **Ruta de Node.js:** Con `which node` se confirmó que el binario apunta correctamente a `/snap/bin/node`.
- **Estado de Apache:** Con `systemctl status apache2` se comprobó que el servicio está habilitado (`enabled`) para arrancar solo al iniciar el sistema y funcionando sin errores (`active (running)`).

![Verificación de logs de instalación, rutas críticas y ubicación de binarios](imgs/2/2.4/verificacion_logs_instalacion_rutas_criticas.png)

![Verificación del estado activo de Apache2 mediante systemctl](imgs/2/2.4/estado_servicio_apache2_systemctl.png)

---

### Fase 3: Automatización y Estrategia de Backup Inmutable (RA3)

**1. Script de Backup (`~/scripts/backup.sh`):** Tras comprobar los UUID definitivos de las particiones (`/dev/sdb1` y `/dev/sdc1`), se creó la carpeta `~/scripts` y dentro el archivo `backup.sh`. Este script comprueba primero con `mountpoint -q "$DESTINO"` que el segundo disco esté realmente montado (para no llenar por error el disco principal si falla el montaje) y comprime el directorio `/var/www/html` con `tar -czf`, guardando el resultado en `/var/www/html/disco2` con la fecha del día en el nombre (`backup_2026-12-11.tar.gz`).

Luego se le dieron permisos de ejecución con `chmod +x ~/scripts/backup.sh`, se lanzó una prueba manual con `sudo ~/scripts/backup.sh` y se comprobó con `ls -lh /var/www/html/disco2/` que el archivo comprimido se había generado bien.

![Verificación de particiones y UUID finales](imgs/3/3.1/verificacion_particiones_y_uuid_finales.png)

![Creación del directorio scripts y apertura en nano](imgs/3/3.1/crear_directorio_y_archivo_script.png)

![Código del script backup.sh en nano](imgs/3/3.1/contenido_script_backup_nano.png)

![Ejecución de prueba y verificación del archivo comprimido](imgs/3/3.1/ejecucion_y_verificacion_script_backup.png)

**2. Automatización mediante `cron`:** Para que la copia de seguridad se haga sola cada noche a las **02:00 AM**, se activó el servicio `cron` con `sudo systemctl enable --now cron` y se verificó su estado con `systemctl status cron`. Después se abrió el planificador de tareas de administrador con `sudo crontab -e` y se añadió la línea `0 2 * * * /home/vboxuser/scripts/backup.sh`.

![Activación y estado del servicio cron](imgs/3/3.2/activar_servicio_cron_systemctl.png)

![Programación de la tarea en sudo crontab -e](imgs/3/3.2/programacion_tarea_crontab.png)

**3. Estrategia de Resiliencia (Regla 3-2-1-1-0) frente a Ransomware:** Tener las copias únicamente en un segundo disco conectado de forma permanente al mismo servidor no basta si entra un *ransomware* con permisos de administrador o si se estropea físicamente la máquina. Para proteger los datos siguiendo la regla **3-2-1-1-0**, esta infraestructura se ampliaría así:

- **3 copias de los datos:** Los archivos originales en producción (`/var/www/html`), la copia diaria local en el segundo disco (`/var/www/html/disco2`) para restauraciones rápidas y una tercera copia externa en la nube.
- **2 soportes diferentes:** Discos virtuales locales en bloque y almacenamiento de objetos en la nube (o un NAS separado).
- **1 copia fuera de la oficina (*Off-site*):** Subida automática y cifrada de los `.tar.gz` a un servicio remoto (como AWS S3 o Backblaze B2) mediante `rclone`, protegiendo los datos ante incendios, robos o averías graves en el servidor local.
- **1 copia inmutable o aislada (*Air-gapped*):** Activar el bloqueo de objetos (**Object Lock / WORM**) en el almacenamiento remoto durante un tiempo fijo (por ejemplo, 30 días), de forma que nadie —ni siquiera un atacante que robe las credenciales del servidor— pueda borrar o cifrar los backups ya subidos.
- **0 errores verificados:** Comprobar la integridad de los archivos comprimidos tras cada copia con `sha256sum` y hacer pruebas periódicas de restauración en un entorno de pruebas para asegurarse de que las copias funcionan de verdad cuando hagan falta.

---

### Fase 4: Hibridación Cloud: El Salto a DevOps (Nube vs. Local)

**1. Estudio Técnico (Nube vs. Local):** El análisis comparativo detallado sobre las ventajas, desafíos y criterios de elección entre el almacenamiento local y los servicios cloud se encuentra recogido de forma independiente en el documento adjunto **`estudioTecnico.md`**.

**2. Configuración Práctica con S3 Local (MinIO) y `rclone`:** Para simular el envío automatizado de copias de seguridad hacia almacenamiento de objetos compatible con S3 (Opción B), se desplegó un servidor local **MinIO** sobre Docker y se conectó mediante `rclone`:

- **Despliegue del servidor S3 local:** Se levantó el contenedor `minio-s3` (`pgsty/silo:latest`) exponiendo el puerto `9000` para la API S3 y el `9001` para la consola web, verificando su correcto arranque a través de `sudo docker logs minio-s3`.

![Despliegue del contenedor MinIO en Docker](imgs/4/4.2/despliegue_contenedor_minio_docker.png)

![Verificación de logs y puertos de MinIO](imgs/4/4.2/verificacion_logs_contenedor_minio.png)

- **Configuración de `rclone` y creación del *bucket*:** Se configuró un nuevo destino remoto llamado `remote` de tipo `s3` (proveedor MinIO) apuntando al endpoint `http://localhost:9000` y se creó el contenedor de destino mediante `rclone mkdir remote:bucket-daw`.

![Configuración del remoto S3 en rclone](imgs/4/4.2/configuracion_remote_rclone_minio.png)

![Creación del bucket remoto con rclone](imgs/4/4.2/creacion_bucket_rclone_mkdir.png)

- **Integración en `~/scripts/backup.sh` y verificación:** Se actualizó el script de respaldo excluyendo las carpetas de montaje internas (`--exclude='html/disco1' --exclude='html/disco2'`) y añadiendo al final la instrucción `rclone --config=/home/vboxuser/.config/rclone/rclone.conf copy "$DESTINO/$ARCHIVO" remote:bucket-daw` para que `cron` pueda localizar las credenciales al ejecutarse como `root`. Finalmente, se ejecutó `sudo ~/scripts/backup.sh` y se verificó con `rclone ls remote:bucket-daw` que el archivo comprimido `backup_2026-12-11.tar.gz` quedó almacenado correctamente en el *bucket* remoto.

![Actualización del script backup.sh con rclone](imgs/4/4.2/script_backup_actualizado_rclone.png)

![Ejecución de prueba con subida a bucket S3](imgs/4/4.2/ejecucion_backup_subida_rclone.png)

![Comprobación del backup subido en remote:bucket-daw](imgs/4/4.2/verificacion_archivo_bucket_rclone.png)