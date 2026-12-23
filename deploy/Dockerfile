FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391 AS Builder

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


# --------------- SLIM STAGE ----------------------


FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391

ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /app

# ---------------- INSTALL DEPENDENCIES -------------

COPY deploy/slim_build_package_lists.txt /tmp/slim_build_package_lists.txt
# Install the packages used by ASE Studio (git, make, python3) and the libraries needed by gem5 and the toolchain
# (how the list was made is explained in the disclaimer)
# gem5 uses an old version of python, 3.10, so we need to install it from the deadsnakes PPA
RUN apt-get update \
    && apt-get install -y software-properties-common ca-certificates \
    && add-apt-repository -y ppa:deadsnakes/ppa \
    && xargs apt-get install -y git make python3 < /tmp/slim_build_package_lists.txt \
    && rm -rf /var/lib/apt/lists/*

# ----------------- END OF INSTALL DEPENDENCIES -------------

# ------------ COPY FROM BUILDER ----------------------

# the actual riscv toolchain, it compiles the riscv for gem5 to simulate
COPY --from=Builder /app/tools/riscv-toolchain/ ./tools/riscv-toolchain/
# the gem5 simulator executable
COPY --from=Builder /app/tools/gem5/build/RISCV/gem5.opt ./tools/gem5/build/RISCV/gem5.opt
# gem5 configuration files for simulating a processor
COPY --from=Builder /app/tools/gem5/configs/ ./tools/gem5/configs/

# -------------- END OF COPY FROM BUILDER ----------------------

# Check at build time if actully every dependency is installed (same commands as in the disclaimer)
RUN ! ldd tools/gem5/build/RISCV/gem5.opt | grep "not found"
RUN ! ldd $(find tools/riscv-toolchain -type f) 2>/dev/null | grep "not found"


# Let the non-root user use root-owned repositories (ase studio uses git for updates, I turned them off in web_entrypoint.py)
# Git is used at startup, otherwise ase studio will crash
RUN git config --system --add safe.directory '*'

# Create the directories that ASE Studio expects to find and make them writable by the non-root user
# /home/ase is used later, it is the directory owned by the non-root user where it can writes programs, results and submissions
# /media/data is for the default volume mount
RUN mkdir -p /home/ase /media/data && chown 1010:1010 /home/ase /media/data

# As in CrownLabs provisioning/standalone/desktop/base: nginx routes the single exposed port,
# supervisord starts the programs, envsubst (gettext-base) fills the nginx template at startup.
# The non-root user must be able to write the logs, the runtime files and the generated nginx.conf
RUN apt-get update \
    && apt-get install -y supervisor nginx gettext-base \
    && mkdir -p /var/log/supervisor \
    && touch /etc/nginx/nginx.conf \
    && chown -R 1010:1010 /var/log/supervisor /var/log/nginx /var/run /run /var/lib/nginx /etc/nginx/nginx.conf

# Configuration files (as in desktop/base), directly put in /etc
COPY deploy/crownlabs/root/ /

# File Browser same version and download as in desktop/base
# Its folder must be writable by 1010
RUN apt-get update \
    && apt-get install -y curl \
    && curl -sSL https://github.com/filebrowser/filebrowser/releases/download/v2.62.1/linux-amd64-filebrowser.tar.gz | tar xz -C /usr/bin filebrowser \
    && mkdir -p /etc/filebrowser \
    && chown 1010:1010 /etc/filebrowser

# The rest of the repository: the original backend and frontend (ase_studio),
# the gem5 configurations, the programs and .git (the backend checks the
# repository branches at startup, so .git must stay in the image).
# Since it is the most changed part (because it is basically everything) I put it there to optimize the cache
COPY . .

# Let ASE Studio attach its submodule to the required branch at build time
RUN python3 -c "from ase_studio.backend import require_startup_repositories; require_startup_repositories()"

# Create a symlink to the (fake) data directory (it will have another symlink to the actual storage)
RUN mv programs defaults \
    && rm -rf results \
    && ln -s /home/ase/data/programs programs \
    && ln -s /home/ase/data/submissions submissions \
    && ln -s /home/ase/data/results results \
    && ln -s /home/ase/data/.ase-studio-env.json .ase-studio-env.json \
    && mkdir m5out && chown 1010:1010 m5out

ENV PYTHONUNBUFFERED=1

ENTRYPOINT ["bash", "/app/deploy/entry.sh"]
# /media/data is the default actual data directory, but it is overridable with arguments
CMD ["/media/data/ase-studio"]