FROM php:8.2-apache
COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions pdo_mysql mysqli redis gd zip bcmath intl
RUN a2enmod rewrite headers
COPY . /var/www/html/
RUN printf '<Directory /var/www/html>\nAllowOverride All\n</Directory>\n<DirectoryMatch "^/var/www/html/(secure|core|app|tests|vendor|docs)(/|$)">\nRequire all denied\n</DirectoryMatch>\n<FilesMatch "^([.]env.*|composer[.](json|lock)|Dockerfile)$">\nRequire all denied\n</FilesMatch>\n<Directory /var/www/html/public/uploads>\nAllowOverride None\nphp_admin_flag engine off\n</Directory>\n' > /etc/apache2/conf-enabled/appchat.conf
RUN mkdir -p /opt/seed public/uploads && cp -a public/uploads/. /opt/seed/
CMD ["sh","-c","a2dismod -f mpm_event mpm_worker; a2enmod mpm_prefork; cp -rn /opt/seed/. public/uploads/; chown -R www-data:www-data public/uploads; exec apache2-foreground"]
