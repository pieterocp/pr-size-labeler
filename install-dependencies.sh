#!/bin/bash
set -euo pipefail

## bashunit
curl -fsSL https://bashunit.com/install.sh | bash -s -- lib 0.51.0

## docpars
DOCPARS_URL="https://github.com/denisidoro/docpars/releases/download/v0.2.0/docpars-v0.2.0-x86_64-unknown-linux-musl.tar.gz"
DOCPARS_TAR="docpars-v0.2.0-x86_64-unknown-linux-musl.tar.gz"
DOCPARS_SHA256="df175d527bf05247666506d9a4e53f8250ec84336545fbe654de91f8d739944d"

wget "$DOCPARS_URL"

echo "${DOCPARS_SHA256}  ${DOCPARS_TAR}" | sha256sum -c -
if [ $? -ne 0 ]; then
  echo "Checksum verification failed!"
  rm -f "$DOCPARS_TAR"
  exit 1
fi

tar xvfz "$DOCPARS_TAR" -C lib/
rm "$DOCPARS_TAR"
