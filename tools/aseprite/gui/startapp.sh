#!/bin/sh
# Lance par la baseimage jlesage dans l'ecran virtuel. /workspace = dossiers
# de l'hote montes par docker-compose.yml (les projets, dont celui-ci et le jeu).

# Preferences de depart, ecrites une seule fois (ensuite, celles de
# l'utilisateur, conservees dans le volume /config, font foi) :
# - screen_scale 2 : a 100 %, sur l'ecran virtuel de 1920 px mis a l'echelle
#   de l'onglet, l'interface est illisible ;
# - current_folder : sinon le selecteur de fichiers s'ouvre dans /config, le
#   HOME technique de la baseimage, au lieu des projets.
ini_dir="${XDG_CONFIG_HOME:-$HOME/.config}/aseprite"
if [ ! -f "$ini_dir/aseprite.ini" ]; then
  mkdir -p "$ini_dir"
  cat > "$ini_dir/aseprite.ini" <<'EOF'
[general]
screen_scale = 2

[file_selector]
current_folder = /workspace
EOF
fi

cd /workspace
exec /opt/aseprite/aseprite "$@"
