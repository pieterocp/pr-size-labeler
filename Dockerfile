FROM alpine:3.22

# Install packages in one layer
RUN apk add --no-cache bash curl jq

ENV HOME=/root
WORKDIR $HOME/bin

# Copy and set permissions in a single step to reduce layers
COPY lib/docpars .
RUN chmod +x docpars

# Copy scripts
COPY entrypoint.sh /entrypoint.sh
COPY src /src

ENTRYPOINT ["/entrypoint.sh"]