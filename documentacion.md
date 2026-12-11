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
