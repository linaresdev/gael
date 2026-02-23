#!/bin/bash

# --- Servicios de Sistema ---
service dbus start
service avahi-daemon start
service cups start
service smbd start

# --- Tareas Laravel ---
if [ ! -d "vendor" ]; then composer install; fi
if [ ! -d "node_modules" ]; then npm install; fi

# --- PHP & Nginx ---
php-fpm -D
echo "🖨️ Servidor de impresión y Laravel listos."
nginx -g "daemon off;"