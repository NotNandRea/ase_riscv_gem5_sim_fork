#!/bin/bash
# Prepare the data on the actual directory and then start ASE Studio

DATA=$1
# create a link to the link contained in /home/ase/data so that ase studio uses this non-root
# owned folder in the selected folder
# -n is for not creating the link inside the folder after a restart of the container
ln -sfn "$DATA" /home/ase/data

mkdir -p "$DATA/programs" "$DATA/submissions" "$DATA/results"
# cp -n: copy only not existing files (so example is not overwritten if the student modifies it)
cp -rn /app/defaults/example "$DATA/programs/"
ln -sf /app/defaults/demo.mk "$DATA/programs/demo.mk"

# substitutes the envvar in nginx template
envsubst '${CROWNLABS_LISTEN_PORT} ${CROWNLABS_BASE_PATH}' < /etc/nginx/nginx.conf.tpl > /etc/nginx/nginx.conf

# runs nginx and ase-studio through supervisor
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf