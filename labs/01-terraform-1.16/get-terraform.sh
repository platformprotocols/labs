#!/bin/bash
# Download Terraform 1.16.4 into ./bin (does not touch your installed terraform), verified by SHA256.
set -euo pipefail
cd "$(dirname "$0")"
V=1.16.4
OS=$(uname -s | tr A-Z a-z); ARCH=$(uname -m); [ "$ARCH" = x86_64 ] && ARCH=amd64
Z="terraform_${V}_${OS}_${ARCH}.zip"
mkdir -p bin && cd bin
[ -x "terraform-$V" ] && { echo "already have bin/terraform-$V"; exit 0; }
curl -fsSLO "https://releases.hashicorp.com/terraform/$V/$Z"
curl -fsSL "https://releases.hashicorp.com/terraform/$V/terraform_${V}_SHA256SUMS" -o SUMS
grep " $Z\$" SUMS | shasum -a 256 -c -
unzip -qo "$Z" terraform && mv terraform "terraform-$V" && rm -f "$Z" SUMS
./terraform-$V version | head -1
