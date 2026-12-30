# Base image ubuntu
FROM ubuntu:24.04

# Installing the packages needed by wisecow
RUN apt-get update && \
    apt-get install -y --no-install-recommends cowsay fortune-mod fortunes-min netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

# cowsay and fortune are installed in /usr/games
ENV PATH="/usr/games:${PATH}"

RUN useradd -m wisecow

WORKDIR /app

COPY wisecow.sh .
RUN chown -R wisecow:wisecow /app

USER wisecow

EXPOSE 4499

CMD ["./wisecow.sh"]