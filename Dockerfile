FROM node:26.15.0 AS node

FROM php:latest

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules

CMD ["composer", "install"]

RUN set -x && \
    export DEBIAN_FRONTEND=noninteractive && \
    apt-get update -yqq && \
    apt-get install apt-file git wget unzip libcurl4-gnutls-dev libicu-dev libmcrypt-dev libvpx-dev libjpeg-dev libpng-dev libxpm-dev zlib1g-dev libfreetype-dev libxml2-dev libexpat1-dev libbz2-dev libgmp3-dev libldap2-dev unixodbc-dev libpq-dev libsqlite3-dev libaspell-dev libsnmp-dev libpcre2-dev libtidy-dev libonig-dev libzip-dev -yqq && \
    docker-php-ext-install mbstring pdo_mysql curl intl gd xml zip bz2 && \
    apt-get install build-essential gnupg2 -yqq && \
    ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx && \
    npm i npm -g && \
    apt-get install chromium firefox-esr -yqq && \
    wget -O FirefoxSetup.tar.xz "https://download.mozilla.org/?product=firefox-latest&os=linux64&lang=en-US" && \
    mkdir /opt/firefox && \
    tar -xJf FirefoxSetup.tar.xz -C /opt/firefox/ && \
    mv /usr/lib/firefox-esr/firefox-esr /usr/lib/firefox-esr/firefox-esr_orig && \
    ln -s /opt/firefox/firefox/firefox /usr/lib/firefox-esr/firefox-esr && \
    apt-get install fonts-ipafont-gothic fonts-ipafont-mincho -yqq && \
    mkdir -p /usr/share/man/man1 && \
    apt-get install openjdk-21-jdk -yqq && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* && \
    curl -fsSL -o /tmp/xdebug.tar.gz https://github.com/xdebug/xdebug/archive/refs/tags/3.6.0alpha1.tar.gz && \
    mkdir -p /tmp/xdebug-src && \
    tar -xzf /tmp/xdebug.tar.gz -C /tmp/xdebug-src --strip-components=1 && \
    cd /tmp/xdebug-src && \
    phpize && \
    ./configure && \
    make -j$(nproc) && \
    make install && \
    cd / && \
    rm -rf /tmp/xdebug-src /tmp/xdebug.tar.gz && \
    docker-php-ext-enable xdebug && \
    curl -sS https://getcomposer.org/installer | php && \
    mv composer.phar /usr/local/bin/composer && \
    chmod +x /usr/local/bin/composer && \
    docker-php-ext-configure gd --with-freetype --with-jpeg && \
    docker-php-ext-install -j$(nproc) gd

WORKDIR /usr/laravel
ENTRYPOINT ["docker-php-entrypoint"]
