FROM node:20-bookworm-slim AS workspace-build
ARG HERMES_WORKSPACE_REF=main

RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && update-ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git -c http.sslCAInfo=/etc/ssl/certs/ca-certificates.crt clone --depth 1 --no-checkout https://github.com/outsourc-e/hermes-workspace.git workspace \
    && cd workspace \
    && git -c http.sslCAInfo=/etc/ssl/certs/ca-certificates.crt fetch --depth 1 origin "${HERMES_WORKSPACE_REF}" \
    && git checkout FETCH_HEAD

WORKDIR /src/workspace
RUN npm ci \
    && npm run build

FROM python:3.11-slim-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl \
        git \
        supervisor \
        nodejs \
        npm \
    && rm -rf /var/lib/apt/lists/*

COPY --from=workspace-build /usr/local/bin/node /usr/local/bin/node
COPY --from=workspace-build /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -sf /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

ENV HERMES_HOME=/opt/data \
    PATH=/opt/hermes-venv/bin:$PATH \
    NODE_ENV=production

RUN python -m venv /opt/hermes-venv \
    && /opt/hermes-venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/hermes-venv/bin/pip install --no-cache-dir hermes-agent

WORKDIR /app/workspace

COPY --from=workspace-build /src/workspace/.next/standalone/ /app/workspace/
COPY --from=workspace-build /src/workspace/.next/static /app/workspace/.next/static
COPY --from=workspace-build /src/workspace/public /app/workspace/public
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

RUN mkdir -p /opt/data /var/log/supervisor

EXPOSE 3000 8642 9119

CMD ["supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
