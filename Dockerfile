FROM php:8.2-fpm

# Aceptar variable del entorno como argumento en tiempo de build
ARG VITE_API_BASE_URL
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL

RUN apt-get update && apt-get install -y \
    nginx git unzip curl libpq-dev libpng-dev libonig-dev libxml2-dev nodejs npm supervisor \
    && docker-php-ext-install pdo pdo_mysql pdo_pgsql mbstring exif pcntl bcmath gd ftp \
    && mkdir -p /var/log/supervisor

WORKDIR /var/www

COPY --from=composer:2.6 /usr/bin/composer /usr/bin/composer
COPY . .

RUN composer install --no-dev --optimize-autoloader

# En este punto, la variable VITE_API_BASE_URL está disponible para Vite
RUN npm install && npm run build

RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache /var/www/public \
    && chmod -R 775 /var/www/storage /var/www/bootstrap/cache /var/www/public

RUN echo 'server { \
    listen 80; \
    server_name localhost; \
    root /var/www/public; \
    index index.php index.html index.htm; \
    location / { \
        try_files $uri $uri/ /index.php?$query_string; \
    } \
    location ~ \.php$ { \
        include fastcgi_params; \
        fastcgi_pass 127.0.0.1:9000; \
        fastcgi_index index.php; \
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name; \
    } \
    location ~ /\.ht { \
        deny all; \
    } \
}' > /etc/nginx/sites-available/default

# Copy supervisor configuration
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 80
CMD ["sh", "-c", "php artisan storage:link --no-interaction && php artisan migrate --force --no-interaction && /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf"]
