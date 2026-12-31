# Production container for Froggie Backend with Tectonic real LaTeX PDF compiler
FROM node:22-bookworm-slim AS base

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl tar xz-utils fontconfig libfontconfig1 libfreetype6 libgraphite2-3 libharfbuzz0b libicu72 libssl3 zlib1g \
  && rm -rf /var/lib/apt/lists/*

# Install Tectonic (x86_64 Linux) into /usr/local/bin/tectonic
ARG TECTONIC_VERSION=0.17.0
RUN curl -fsSL "https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%40${TECTONIC_VERSION}/tectonic-${TECTONIC_VERSION}-x86_64-unknown-linux-musl.tar.gz" -o /tmp/tectonic.tar.gz \
  && tar -xzf /tmp/tectonic.tar.gz -C /usr/local/bin tectonic \
  && rm -f /tmp/tectonic.tar.gz \
  && tectonic --version

# Pre-warm TeX Live bundle + common resume, certificate, book, paper & Beamer packages into container cache
ENV TECTONIC_CACHE_DIR=/opt/tectonic-cache
RUN mkdir -p /opt/tectonic-cache \
  && printf '%s\n' \
    '\documentclass[10pt,a4paper]{article}' \
    '\usepackage[margin=0.55in]{geometry}' \
    '\usepackage[explicit]{titlesec}' \
    '\usepackage{enumitem,hyperref,xcolor,graphicx,tabularx,multicol,paracol,tcolorbox,fontawesome5,booktabs,amsmath,amssymb,tikz,fancyhdr,setspace,lmodern}' \
    '\begin{document}\textbf{\sffamily Warmup} {\footnotesize x} {\small \scshape Y} \href{https://froggie.site}{F}\end{document}' \
    > /tmp/warmup10.tex \
  && printf '%s\n' \
    '\documentclass[11pt,a4paper,landscape]{article}' \
    '\usepackage[margin=0.4in]{geometry}' \
    '\usepackage{xcolor,paracol,titlesec,graphicx,tikz,hyperref,setspace,lmodern}' \
    '\begin{document}{\small Warmup 11pt}\begin{tikzpicture}\node[font=\footnotesize\bfseries]{PHOTO};\end{tikzpicture}\end{document}' \
    > /tmp/warmup11.tex \
  && printf '%s\n' \
    '\documentclass[12pt,a4paper]{book}' \
    '\usepackage{amsmath,booktabs,fancyhdr,geometry,hyperref,xcolor,listings}' \
    '\begin{document}\chapter{Warmup}Warmup 12pt\end{document}' \
    > /tmp/warmup12.tex \
  && printf '%s\n' \
    '\documentclass[aspectratio=169]{beamer}' \
    '\usetheme{default}' \
    '\usepackage{tikz,booktabs,amsmath,hyperref}' \
    '\begin{document}\begin{frame}{Warmup}Slide\end{frame}\end{document}' \
    > /tmp/warmup_beamer.tex \
  && tectonic --untrusted -o /tmp /tmp/warmup10.tex \
  && tectonic --untrusted -o /tmp /tmp/warmup11.tex \
  && tectonic --untrusted -o /tmp /tmp/warmup12.tex \
  && tectonic --untrusted -o /tmp /tmp/warmup_beamer.tex \
  && rm -f /tmp/warmup*.tex /tmp/warmup*.pdf

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build && npm prune --omit=dev

ENV NODE_ENV=production
ENV PORT=4000
ENV LATEX_BIN=/usr/local/bin/tectonic
EXPOSE 4000

CMD ["node", "dist/server.js"]
