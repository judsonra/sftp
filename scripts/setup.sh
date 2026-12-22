#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root=${SFTP_STATE:-./state}
mkdir -p "$root/host"
chmod 700 "$root" "$root/host"
for alg in ed25519 rsa; do
    key="$root/host/ssh_host_${alg}_key"
    if [[ ! -f $key ]]; then
        [[ ! -e $key.pub ]] || { echo "Chave privada ausente: restaure o backup" >&2; exit 1; }
        ssh-keygen -q -t "$alg" -N '' -f "$key"
    fi
    chmod 600 "$key"
    ssh-keygen -y -P '' -f "$key" >/dev/null
done
mkdir -p "$root/data"
mkdir -p "$root/clients"
