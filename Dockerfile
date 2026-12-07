# Stage 1: Build Server
FROM golang:1.27.4-bookworm AS go_build_stage

WORKDIR /app

RUN apt-get update \
&& apt-get install make \
&& rm -rf /var/lib/apt/lists/*

COPY fider/go.mod fider/go.sum fider/Makefile ./ 
RUN go mod download

COPY fider/ .  
RUN make build-server

# Stage 2: Build all UI Assets + SSR
FROM node:22.3-bookworm-slim AS node_build_stage 

WORKDIR /app

RUN apt update \
&& apt install make \
&& rm -rf /var/lib/apt/lists/*

COPY fider/package-lock.json fider/package.json fider/Makefile ./  
RUN npm ci

COPY fider/ .  
RUN make build-ui && make build-ssr 

# Stage 3:
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends ca-certificates \
    && update-ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system fider \
    && useradd --system --gid fider --no-create-home fider

WORKDIR /app

COPY --from=go_build_stage /app/fider .
COPY --from=go_build_stage /app/migrations ./migrations
COPY --from=node_build_stage /app/dist ./dist
COPY --from=node_build_stage /app/ssr.js . 

COPY --from=node_build_stage /app/locale ./locale 
COPY --from=node_build_stage /app/app ./app
COPY --from=node_build_stage /app/etc ./etc
COPY --from=node_build_stage /app/scripts ./scripts
COPY --from=node_build_stage /app/views ./views
COPY --from=node_build_stage /app/static ./static

USER fider 
EXPOSE 3000
SHELL ["/bin/bash", "-c"]
CMD ./fider migrate && ./fider