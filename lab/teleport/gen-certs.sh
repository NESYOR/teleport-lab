#!/bin/bash

# Generate self-signed certificates for Teleport proxy
mkdir -p certs

# Generate private key
openssl genrsa -out certs/proxy_key.pem 2048

# Generate self-signed certificate
openssl req -new -x509 -key certs/proxy_key.pem -out certs/proxy_cert.pem -days 365 \
  -subj "/C=US/ST=State/L=City/O=Org/CN=localhost"

echo "Certificates generated in certs/"
ls -la certs/
