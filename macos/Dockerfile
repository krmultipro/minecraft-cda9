# Le même environnement Linux amd64 tourne sur Mac et dans le navigateur sous Windows.
FROM lscr.io/linuxserver/webtop:ubuntu-xfce@sha256:0525c88f16b68821d3f74d0550424856b97492633eb46b03bbebe116e4147282

RUN curl -fsSL --retry 3 -o /tmp/portablemc.tar.gz \
        https://github.com/theorzr/portablemc/releases/download/v5.0.6/portablemc-5.0.6-linux-x86_64-gnu.tar.gz \
    && echo '9b55d0d75b4e5a30d697109869a301009c5927883d34746ce212605e8a61ecad  /tmp/portablemc.tar.gz' | sha256sum -c - \
    && tar -xzf /tmp/portablemc.tar.gz -C /usr/local/bin --strip-components=1 \
        portablemc-5.0.6-linux-x86_64-gnu/portablemc \
    && portablemc --version \
    && rm /tmp/portablemc.tar.gz

COPY suivre.sh /usr/local/bin/minecraft-suivi
COPY session.sh /usr/local/bin/minecraft-session
RUN chmod 755 /usr/local/bin/minecraft-session \
    && printf '%s\n' '[Desktop Entry]' 'Type=Application' 'Name=Minecraft' \
        'Exec=/usr/local/bin/minecraft-session' > /etc/xdg/autostart/minecraft.desktop

ENV TITLE="Minecraft CDA" START_DOCKER=false LIBGL_ALWAYS_SOFTWARE=1
