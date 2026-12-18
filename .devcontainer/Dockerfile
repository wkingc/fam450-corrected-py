FROM node:22-bookworm-slim AS codex
RUN npm install -g @openai/codex && codex --version

FROM python:3.15.3-slim-trixie
ARG R_VERSION=4.6.2
ENV PATH="/opt/R/${R_VERSION}/bin:${PATH}"
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && curl -fsSL "https://cdn.posit.co/r/debian-13/pkgs/r-${R_VERSION}_1_$(dpkg --print-architecture).deb" -o /tmp/r.deb \
    && apt-get install -y --no-install-recommends /tmp/r.deb \
        git openssh-client less sudo libgomp1 pkg-config libuv1-dev libharfbuzz-dev \
        libfribidi-dev libfontconfig1-dev libxml2-dev libpng-dev \
    && rm /tmp/r.deb && rm -rf /var/lib/apt/lists/*

ARG QUARTO_VERSION=1.8.27
RUN curl -fsSL "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-$(dpkg --print-architecture).deb" -o /tmp/quarto.deb \
    && dpkg -i /tmp/quarto.deb && rm /tmp/quarto.deb && quarto --version

COPY renv.lock /tmp/renv.lock
ENV R_LIBS_SITE=/opt/R/site-library
RUN mkdir -p "$R_LIBS_SITE" \
    && Rscript -e 'install.packages("renv", lib=Sys.getenv("R_LIBS_SITE"), repos="https://cloud.r-project.org")' \
    && RENV_CONFIG_CACHE_ENABLED=FALSE Rscript -e 'options(renv.config.install.parallel=TRUE, Ncpus=5); renv::restore(library=Sys.getenv("R_LIBS_SITE"), lockfile="/tmp/renv.lock", prompt=FALSE)' \
    && Rscript -e 'library(kableExtra); library(reticulate); library(rmarkdown)'

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt jupyter nbclient pyyaml
ENV RETICULATE_PYTHON=/usr/local/bin/python QUARTO_PYTHON=/usr/local/bin/python \
    R_PROFILE_USER=/dev/null

COPY --from=codex /usr/local/bin/node /usr/local/bin/node
COPY --from=codex /usr/local/lib/node_modules/@openai /usr/local/lib/node_modules/@openai
RUN ln -s /usr/local/lib/node_modules/@openai/codex/bin/codex.js /usr/local/bin/codex \
    && useradd -m -s /bin/bash vscode \
    && echo 'vscode ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/vscode
USER vscode

# Exercise the same R-to-Python call as the tutorial, without the host .venv.
RUN cd /tmp && codex --version && python -m pip check \
    && python -c 'import ipykernel, nbclient, session_info, yaml' \
    && Rscript -e 'pkg <- jsonlite::read_json("renv.lock")$Packages; stopifnot(all(vapply(pkg, function(p) packageVersion(p$Package) == p$Version, logical(1))))' \
    && Rscript -e 'fam <- reticulate::import("fam450", convert=FALSE); df <- fam$fam450gt()$reset_index(); stopifnot("Sample Size" %in% names(reticulate::py_to_r(df$to_dict(orient="list"))))'
