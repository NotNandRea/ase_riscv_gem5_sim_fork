FROM ubuntu:24.04

# The installers run apt non-interactively
ENV DEBIAN_FRONTEND=noninteractive

# What the installers expect to find but do not install themselves
RUN apt-get update \
    && apt-get install -y git sudo python3 python3-virtualenv software-properties-common ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy only what the installers read, so changing the application code later
# does not invalidate the cache and rebuild the toolchain and gem5
COPY ase_studio_branches.json ./
COPY utils/ ./utils/

# Build the RISC-V toolchain and gem5
RUN ./utils/installation.sh toolchain
RUN ./utils/installation.sh gem5

# Let the non-root user use root-owned repositories
RUN git config --system --add safe.directory '*'

# ONLY TO MAKE THE MYDRIVE MOUNT WORK WITH UNNAMED VOLUMES WITH DOCKER COMPOSE
RUN mkdir -p /media/mydrive && chown 1010:1010 /media/mydrive

# The rest of the repository: the original backend and frontend (ase_studio),
# the gem5 configurations, the programs and .git (the backend checks the
# repository branches at startup, so .git must stay in the image).
# The original setup_default replaces the copy rewritten by installation.sh
COPY . .

# Let ASE Studio attach its submodule to the required branch at build time, 
RUN python3 -c "from ase_studio.backend import require_startup_repositories; require_startup_repositories()"

# MODIFIED HERE AND NOT IN THE CODE BEACAUSE SO IT DOES NOT HAVE CONFLICT WITH FUTURE MERGES
RUN sed -i 's|await fetch(url, options)|await fetch("." + url, options)|' ase_studio/frontend/studio.js

# Student data lives actually on mydrive, the container uses the directories in the image as symlinks
RUN mv programs defaults \
    && rm -rf results \
    && ln -s /media/mydrive/ase-studio/programs programs \
    && ln -s /media/mydrive/ase-studio/submissions submissions \
    && ln -s /media/mydrive/ase-studio/results results \
    && ln -s /media/mydrive/ase-studio/.ase-studio-env.json .ase-studio-env.json \
    && mkdir m5out && chown 1010:1010 m5out

ENV PYTHONUNBUFFERED=1

CMD ["bash", "/app/entry.sh"]