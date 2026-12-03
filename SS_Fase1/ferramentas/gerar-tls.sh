#!/usr/bin/env bash
set -euo pipefail
umask 077
dir=${1:?Indica uma pasta NOVA fora do projeto}
mkdir -- "$dir"
cd -- "$dir"
openssl req -x509 -newkey rsa:3072 -nodes -sha256 -days 365 -subj '/CN=CA de laboratorio SS' -keyout ca.key -out ca.crt -addext 'basicConstraints=critical,CA:TRUE' -addext 'keyUsage=critical,keyCertSign,cRLSign'
openssl req -new -newkey rsa:2048 -nodes -subj '/CN=portal.ss.test' -keyout portal.key -out portal.csr
printf '%s\n' 'basicConstraints=critical,CA:FALSE' 'subjectAltName=DNS:portal.ss.test' 'extendedKeyUsage=serverAuth' 'keyUsage=critical,digitalSignature,keyEncipherment' > portal.ext
openssl x509 -req -in portal.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 90 -sha256 -extfile portal.ext -out portal.crt
openssl verify -CAfile ca.crt -purpose sslserver -verify_hostname portal.ss.test portal.crt
