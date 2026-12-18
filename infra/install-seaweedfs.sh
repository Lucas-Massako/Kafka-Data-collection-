#!/usr/bin/env bash
set -euo pipefail

# Adaptation macOS (Mac Intel) : archive darwin_amd64 au lieu de linux_amd64.
# Empreinte calculée sur l'archive officielle 4.58 (MD5 identique au fichier .md5 publié).
case "$(uname -s)-$(uname -m)" in
  Darwin-x86_64) os=darwin; arch=amd64; digest=26a095630f61bf16ea7585cb4ff4eef737a60a10d641a98345e21d4094ff203f ;;
  Linux-x86_64) os=linux; arch=amd64; digest=3cb3b788cd8fee3405599af32ac06a47f19d9087b4beed57239befe765f2b7d7 ;;
  Linux-aarch64) os=linux; arch=arm64; digest=b9fc4cc129c76422b05bb78e3604c5e1df6c8ef3611f3a32e9d1f53762f94a1f ;;
  *) echo "Architecture sans archive vérifiée pour cet atelier" >&2; exit 1 ;;
esac
mkdir -p .runtime/seaweedfs
cd .runtime/seaweedfs
archive="${os}_$arch.tar.gz"
if [[ ! -f $archive ]]; then
  curl -fSsL "https://github.com/seaweedfs/seaweedfs/releases/download/4.58/$archive" -o "$archive.part"
  mv "$archive.part" "$archive"
fi
printf '%s  %s\n' "$digest" "$archive" | shasum -a 256 -c -
tar -xzf "$archive" weed
./weed version
