# Gael
<p>Contenedor con musculos para Laravel 12</p>

### Tips para laravel
```
Vite: Si vas a desarrollar en tiempo real, recuerda que en tu vite.config.js debes configurar el host como 0.0.0.0 para que el contenedor pueda exponer el puerto 5173 correctamente hacia tu máquina local.
```

### Permisos para que el usuario laravel pueda correr comando cups
```
RUN usermod -aG lp,lpadmin www-data
```