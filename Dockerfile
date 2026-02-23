FROM php:8.3-fpm

ENV USERAPP=lara
ENV GROUPAPP=lara
ENV UID=1000
ENV GID=1000

# 1. Instalación de dependencias (Incluyendo Drivers de Impresoras)
RUN apt-get update && apt-get install -y \
    nginx \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    git \
    curl \
    libzip-dev \
    # --- Soporte de Impresión Avanzado ---
    cups \
    cups-client \
    cups-bsd \
    printer-driver-all \
    printer-driver-gutenprint \
    hpijs \
    hplip \
    avahi-daemon \
    # --- Samba ---
    samba \
    smbclient \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 2. Node.js 20 LTS
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs

# 3. Extensiones de PHP
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip

# 4. Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# 5. Configuración de CUPS (Acceso Total para Administración)
RUN useradd -G lpadmin admin && echo "admin:admin" | chpasswd
RUN sed -i 's/Listen localhost:631/Listen 0.0.0.0:631/' /etc/cups/cupsd.conf && \
    sed -i 's/Browsing Off/Browsing On/' /etc/cups/cupsd.conf && \
    sed -i 's/<Location \/>/<Location \/>\n  Allow All/' /etc/cups/cupsd.conf && \
    sed -i 's/<Location \/admin>/<Location \/admin>\n  Allow All/' /etc/cups/cupsd.conf && \
    sed -i 's/<Location \/admin\/conf>/<Location \/admin\/conf>\n  Allow All/' /etc/cups/cupsd.conf

# 6. Archivos de proyecto y Config
COPY --chown=www-data:www-data ./www /var/www
COPY --chown=www-data:www-data ./etc /home/$USERAPP/etc
#COPY ./docker/nginx.conf /etc/nginx/sites-available/default
#COPY ./docker/smb.conf /etc/samba/smb.conf
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache

# 7. Entrypoint
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# 8.Crear usuario y grupo
RUN groupadd -g $GID $GROUPAPP && \
    useradd -u $UID -g $GID -s /bin/bash -md /home/$USERAPP $USERAPP

WORKDIR /home/$USERAPP/www

EXPOSE 80 5173 631 139 445

ENTRYPOINT ["entrypoint.sh"]