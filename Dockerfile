# Client Minecraft Java x86_64 pour Linux (X11/XWayland) et Windows (WSLg).
FROM debian:trixie-slim

RUN apt-get update \
    && apt-get -o APT::Status-Fd=1 install -y --no-install-recommends \
        ca-certificates curl fontconfig fonts-dejavu-core \
        libasound2t64 libpulse0 libgl1 libgl1-mesa-dri libglx-mesa0 \
        libx11-6 libxext6 libxrender1 libxtst6 \
        libxcursor1 libxi6 libxinerama1 libxrandr2 libxxf86vm1 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 3 -o /tmp/portablemc.tar.gz \
        https://github.com/theorzr/portablemc/releases/download/v5.0.6/portablemc-5.0.6-linux-x86_64-gnu.tar.gz \
    && echo '9b55d0d75b4e5a30d697109869a301009c5927883d34746ce212605e8a61ecad  /tmp/portablemc.tar.gz' | sha256sum -c - \
    && tar -xzf /tmp/portablemc.tar.gz -C /usr/local/bin --strip-components=1 \
        portablemc-5.0.6-linux-x86_64-gnu/portablemc \
    && portablemc --version \
    && rm /tmp/portablemc.tar.gz

ARG MINECRAFT_UID=1000
RUN useradd --create-home --uid "$MINECRAFT_UID" minecraft
USER minecraft
WORKDIR /home/minecraft

ENTRYPOINT ["portablemc"]
CMD ["start", "-u", "Joueur", "1.21.1"]
