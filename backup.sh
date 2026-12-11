#!/bin/bash

# Directorio del software web
ORIGEN="/var/www/html"

# Disco destinado a las copias de seguridad
DESTINO="/var/www/html/disco2"

# Fecha actual
FECHA=$(date +%F)

# Comprobar que el disco está montado
if ! mountpoint -q "$DESTINO"; then
    echo "Error: el disco de backups no está montado."
    exit 1
fi

# Comprimir los archivos de la web
tar --exclude='html/disco1' --exclude='html/disco2' \
-czf "$DESTINO/backup_$FECHA.tar.gz" -C /var/www html

# Comprobar el resultado
if [ $? -eq 0 ]; then
    echo "Backup realizado correctamente: backup_$FECHA.tar.gz"
else
    echo "Error al realizar el backup."
    exit 1
fi
