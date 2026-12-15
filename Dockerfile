FROM curlimages/curl:8.14.1

USER root
ENV HOME=/root
WORKDIR $HOME/bin

# Layers are ordered from least to most frequently changing, so editing the
# scripts only rebuilds the last two COPY layers.

# bash and jq come from pre-built images, so the build needs no `apk add` network round trip.
COPY --from=bash:5.3 /usr/local/bin/bash /usr/local/bin/bash
COPY --from=bash:5.3 /usr/lib/libncursesw.so.6 /usr/lib/libncursesw.so.6
COPY --from=ghcr.io/jqlang/jq:1.8.1 /jq /usr/local/bin/jq

# Vendored binary: changes only when docpars is upgraded
COPY --chmod=755 lib/docpars .

# Action code: changes most often, so it goes last
COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY src /src

ENTRYPOINT ["/entrypoint.sh"]
