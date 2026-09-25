# Aseprite compile depuis les sources, en deux variantes (cibles) :
#
#   cli : ligne de commande seule, pilotee en Lua par ase.ps1 (l'agent)
#   gui : l'interface complete, servie dans le navigateur (l'utilisateur)
#
# Pourquoi Aseprite plutot que Pixelorama / LibreSprite / Krita : c'est le seul
# des quatre dont l'API de script (Lua) fonctionne entierement sans interface
# (`aseprite -b --script`) — calques, frames, tags d'animation, palettes, export
# PNG/GIF/planche. Pixelorama n'expose en CLI que l'export ; LibreSprite
# desactive en mode batch tout ce qui passe par ses commandes ; Krita est lourd
# et son scripting suppose l'interface.
#
# Licence : le code source d'Aseprite n'est pas libre, mais son EULA autorise
# explicitement a le compiler "for your own personal purpose". Ces images ne
# doivent donc PAS etre publiees sur un registre ni partagees.

FROM ubuntu:24.04 AS source

ARG ASEPRITE_VERSION=v1.3.18.6

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates git cmake ninja-build g++ \
        libpixman-1-dev libfreetype6-dev libharfbuzz-dev zlib1g-dev \
        libx11-dev libxcursor-dev libxi-dev libxrandr-dev libgl1-mesa-dev \
        libfontconfig1-dev \
    && rm -rf /var/lib/apt/lists/*

# HTTP/1.1 force : voir CLAUDE.md, "Incidents connus" — sous BuildKit, un clone
# GitHub en HTTP/2 peut recevoir un 401 sur un depot pourtant public. Reglage
# global pour qu'il s'applique aussi aux ~30 sous-modules.
RUN git config --global http.version HTTP/1.1 \
    && git clone --depth 1 --branch ${ASEPRITE_VERSION} --recursive \
        https://github.com/aseprite/aseprite.git /src


# --- Variante CLI -----------------------------------------------------------
# LAF_BACKEND=none : variante "cli" de la CI officielle d'Aseprite. Pas de Skia,
# pas de fenetre, pas de X11 : le binaire ne sait que traiter des fichiers et
# executer des scripts.
FROM source AS build-cli
RUN cmake -S /src -B /src/build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DLAF_BACKEND=none \
        -DENABLE_SCRIPTING=ON \
        -DENABLE_TESTS=OFF \
    && ninja -C /src/build aseprite


# --- Variante interface -----------------------------------------------------
# Procedure de INSTALL.md pour Linux : clang + libstdc++, Skia precompile par
# Aseprite (branche m124). L'URL exacte vient du script de laf livre avec les
# sources : elle suit donc toujours la version d'Aseprite clonee.
FROM source AS build-gui
RUN apt-get update && apt-get install -y --no-install-recommends clang curl unzip \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /tmp/skia.zip "$(bash /src/laf/misc/skia-url.sh release linux x64)" \
    && unzip -q /tmp/skia.zip -d /skia && rm /tmp/skia.zip
# Actualites et verification de mises a jour coupees : l'appli n'a rien a faire
# sur Internet.
RUN CC=clang CXX=clang++ cmake -S /src -B /src/build-gui -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CXX_FLAGS:STRING=-stdlib=libstdc++ \
        -DCMAKE_EXE_LINKER_FLAGS:STRING=-stdlib=libstdc++ \
        -DLAF_BACKEND=skia \
        -DSKIA_DIR=/skia \
        -DSKIA_LIBRARY_DIR=/skia/out/Release-x64 \
        -DSKIA_LIBRARY=/skia/out/Release-x64/libskia.a \
        -DENABLE_NEWS=OFF \
        -DENABLE_UPDATER=OFF \
        -DENABLE_TESTS=OFF \
    && ninja -C /src/build-gui aseprite


# --- Image interface : Aseprite dans le navigateur ---------------------------
# jlesage/baseimage-gui : Xvfb + gestionnaire de fenetres + noVNC. L'appli
# tourne dans un ecran virtuel, le navigateur l'affiche sur le port 5800.
FROM jlesage/baseimage-gui:ubuntu-24.04-v4 AS gui
RUN add-pkg libpixman-1-0 libfreetype6 libharfbuzz0b zlib1g libfontconfig1 \
        libx11-6 libxcursor1 libxi6 libxrandr2 libgl1 fonts-dejavu-core
COPY --from=build-gui /src/build-gui/bin/aseprite /opt/aseprite/aseprite
COPY --from=build-gui /src/build-gui/bin/data /opt/aseprite/data
COPY gui/startapp.sh /startapp.sh
RUN chmod +x /startapp.sh && set-cont-env APP_NAME "Aseprite"


# --- Image CLI (cible par defaut : derniere du fichier) ----------------------
FROM ubuntu:24.04 AS cli

RUN apt-get update && apt-get install -y --no-install-recommends \
        libpixman-1-0 libfreetype6 libharfbuzz0b zlib1g libfontconfig1 \
        libx11-6 libxcursor1 libxi6 libxrandr2 libgl1 \
    && rm -rf /var/lib/apt/lists/*

# Le binaire cherche son dossier `data/` a cote de lui.
COPY --from=build-cli /src/build/bin/aseprite /opt/aseprite/aseprite
COPY --from=build-cli /src/build/bin/data /opt/aseprite/data
RUN ln -s /opt/aseprite/aseprite /usr/local/bin/aseprite

# Copie de secours : ase.ps1 monte aseprite/scripts par-dessus, pour que les
# modifier ne demande pas de reconstruire l'image.
COPY scripts /app
WORKDIR /data
ENTRYPOINT ["aseprite", "-b"]
