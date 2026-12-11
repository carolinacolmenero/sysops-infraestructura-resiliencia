# SysOps: Infraestructura y Resiliencia

Proyecto práctico de administración de sistemas orientado a preparar un servidor web en un entorno de producción virtualizado, minimizar su superficie de ataque y automatizar copias de seguridad con almacenamiento local e híbrido.

## Objetivo

El proyecto transforma una máquina Ubuntu Server en VirtualBox en una infraestructura web básica y resiliente:

- Optimizar el almacenamiento mediante discos independientes y montajes persistentes.
- Auditar y reducir el software innecesario.
- Instalar y verificar las herramientas principales del entorno web.
- Automatizar respaldos locales diarios.
- Evaluar una ampliación híbrida hacia almacenamiento compatible con S3.
- Documentar la estrategia de recuperación y protección frente a desastres.

## Entorno

| Componente | Implementación |
|---|---|
| Hipervisor | Oracle VirtualBox |
| Sistema operativo | Ubuntu Server |
| Servidor web | Apache 2.4.66 |
| Runtime | Node.js 24.23.0 mediante Snap |
| Gestor de paquetes | APT y Snap |
| Planificador | Cron |
| Almacenamiento | Discos virtuales GPT con ext4 |
| Copias locales | Archivo `.tar.gz` diario |
| Copias híbridas | rclone con servidor S3 compatible, MinIO en Docker |

## Arquitectura de almacenamiento

```text
/var/www/html
├── contenido web
├── disco1/  # almacenamiento separado
└── disco2/  # destino de las copias de seguridad

/dev/sdb1 ── /var/www/html/disco1
/dev/sdc1 ── /var/www/html/disco2
```

Los discos utilizan UUID en `/etc/fstab` para evitar dependencias del nombre dinámico de dispositivo. Se añadió `fstrim.timer` para mantener el rendimiento y se excluyeron los puntos de montaje internos del archivo de respaldo.

## Fases realizadas

### 1. Preparación del almacenamiento

- Creación de dos discos virtuales de 5 GB en VirtualBox.
- Inicialización con tablas de particiones GPT.
- Formateo de las particiones como ext4.
- Montaje persistente con UUID en `/etc/fstab`.
- Activación de `fstrim.timer`.
- Comprobación de espacio con `df` y `du`.

### 2. Auditoría y saneamiento

- Generación de un inventario inicial en `auditoria_inicial.txt`.
- Identificación y eliminación de servicios innecesarios, como CUPS y Avahi.
- Eliminación de paquetes huérfanos y limpieza de la caché de APT.
- Instalación de Apache, Curl, Git y Node.js.
- Verificación del estado de Apache y de las rutas críticas de logs y binarios.

### 3. Copias de seguridad

El script [`backup.sh`](backup.sh) comprueba que el disco de respaldo esté montado y genera una copia comprimida del directorio web:

```bash
chmod +x backup.sh
sudo ./backup.sh
```

El archivo generado sigue este formato:

```text
backup_YYYY-MM-DD.tar.gz
```

Cron ejecuta el respaldo diariamente a las 02:00 mediante:

```cron
0 2 * * * /home/vboxuser/scripts/backup.sh
```

La ejecución incluye una comprobación del punto de montaje para evitar que el respaldo se escriba por error en el disco principal si falla el montaje secundario.

### 4. Hibridación con S3

Como prueba de concepto, se desplegó MinIO en Docker para simular almacenamiento compatible con S3. El servicio fue configurado como un remoto de rclone llamado `remote`, con un bucket denominado `bucket-daw`.

Ejemplo de operaciones utilizadas:

```bash
sudo docker run --name minio-s3 \
  -p 9000:9000 -p 9001:9001 \
  pgsty/silo:latest

rclone mkdir remote:bucket-daw
rclone copy /var/www/html/disco2/backup_YYYY-MM-DD.tar.gz remote:bucket-daw
rclone ls remote:bucket-daw
```

Los comandos anteriores requieren una configuración válida de rclone y credenciales propias. Cuando cron ejecuta el respaldo como root, la configuración debe ser accesible mediante una ruta absoluta o un archivo dedicado.

## Estrategia de resiliencia

La documentación adopta una estrategia basada en la regla **3-2-1-1-0**:

1. Tres copias de los datos.
2. Dos tipos de soporte.
3. Una copia fuera de la ubicación principal.
4. Una copia inmutable o aislada.
5. Cero errores comprobados mediante integridad y restauraciones periódicas.

Los respaldos locales permiten recuperaciones rápidas. El almacenamiento externo protege frente a incendios, robos y ataques de ransomware. La combinación de ambos reduce el riesgo sin sacrificar completamente la rapidez de restauración.

## Documentación

- [`documentacion.md`](documentacion.md): guía detallada de las fases, procedimientos y evidencias.
- [`EstudioTecnico.md`](EstudioTecnico.md): comparación técnica entre almacenamiento local y cloud.
- [`backup.sh`](backup.sh): script de generación de copias locales.
- [`auditoria_inicial.txt`](auditoria_inicial.txt): inventario inicial del servidor.
- [`imgs/`](imgs): capturas de las distintas fases.

## Comprobaciones principales

```bash
# Sistema de archivos
lsblk -f
df -h

# Servicios
systemctl status apache2
systemctl status cron
systemctl status fstrim.timer

# Respaldo
ls -lh /var/www/html/disco2

# Copia remota
rclone ls remote:bucket-daw
```

## Resultado

La infraestructura cuenta con almacenamiento persistente separado, mantenimiento automatizado del disco, servicios esenciales verificados, copias locales programadas y una prueba funcional de replicación hacia almacenamiento compatible con S3. Los documentos asociados sirven como guía reproducible y como registro de las decisiones tomadas.
