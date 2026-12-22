#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root=${SFTP_STATE:-./state}
case "$(realpath -m "$root")" in
    /|"$HOME"|"$PWD") echo "Escolha um diretório dedicado" >&2; exit 1 ;;
esac
mkdir -p "$root"
exec 9>"$root/.lock"
flock -x 9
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
mkdir -p "$root/revoked"
mkdir -p "$root/vault"
