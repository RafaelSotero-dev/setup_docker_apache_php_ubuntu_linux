FROM ubuntu/apache2

# Install PHP 8.4 and required extensions for Laravel
ENV DEBIAN_FRONTEND=noninteractive
ENV USER=root
ENV WORKDIR=/var/www/html/contents


RUN apt-get update \
    && apt-get install -y gnupg2 curl unzip zip git vim \
    && apt-get update \
    && apt-get install -y php8.4 libapache2-mod-php8.4 php8.4-cli php8.4-fpm php8.4-mbstring php8.4-xml php8.4-curl php8.4-zip php8.4-gd php8.4-mysql php8.4-pgsql php8.4-sqlite3 php8.4-bcmath php8.4-intl php8.4-soap php8.4-opcache libonig-dev libzip-dev  \
    && rm -rf /var/lib/apt/lists/*

RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.1/install.sh | bash

ENV NVM_DIR=/root/.nvm
ENV NODE_VERSION=24.8.0

RUN . "$NVM_DIR/nvm.sh" && \
    nvm install $NODE_VERSION && \
    nvm alias default $NODE_VERSION && \
    nvm use default

# Enable Apache mod_rewrite and PHP mods
RUN a2enmod rewrite

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
    && chmod +x /usr/local/bin/composer \
    && composer --version

RUN composer global require laravel/installer

COPY ./config/apache2 /etc/apache2/

COPY ./config/php/apache2 /etc/php/8.4/apache2
COPY ./contents /var/www/html/contents

WORKDIR /var/www/html/contents

EXPOSE 80

RUN chmod 777 /var/www/html/contents

ENV PATH=/root/.config/composer/vendor/bin/:${PATH}
ENV NODE_PATH=$NVM_DIR/versions/node/v$NODE_VERSION/lib/node_modules
ENV PATH=$NVM_DIR/versions/node/v$NODE_VERSION/bin:$PATH

RUN rm -rf /var/www/html/index.html

CMD ["/usr/sbin/apache2ctl", "-D", "FOREGROUND"]