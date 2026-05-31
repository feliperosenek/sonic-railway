# Fast full-text search backend (Sonic Channel on TCP 1491)
# https://github.com/valeriansaliou/sonic

ARG SONIC_VERSION=v1.5.1
FROM valeriansaliou/sonic:${SONIC_VERSION}

COPY config.cfg /etc/sonic.cfg

EXPOSE 1491
