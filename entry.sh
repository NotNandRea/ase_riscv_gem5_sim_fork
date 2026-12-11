#!/bin/bash
# Prepare the  data on  mydrive and then start ASE Studio

DATA=/media/mydrive/ase-studio

mkdir -p "$DATA/programs" "$DATA/submissions" "$DATA/results"
# cp -n: copy only not existing files (so example is not overwritten if the student modifies it)
cp -rn /app/defaults/example "$DATA/programs/"
ln -sf /app/defaults/demo.mk "$DATA/programs/demo.mk"

exec python3 /app/web_entrypoint.py