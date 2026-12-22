#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root=${SFTP_STATE:-./state}
action=${1:-}
name=${2:-}
[[ $name =~ ^[a-z][a-z0-9_-]{0,30}$ ]] || { echo "Nome de cliente inválido" >&2; exit 1; }
exec 9>"$root/.lock"
flock -x 9
client=$root/clients/$name
case "$action" in
    add)
        [[ ! -e $client && ! -e $root/revoked/$name ]] || { echo "Nome reservado" >&2; exit 1; }
        tmp=$(mktemp -d "$root/clients/.new.XXXXXXXX")
        trap 'rm -f "$tmp/key.pub" "$tmp/uid"; rmdir "$tmp" 2>/dev/null || true' EXIT
        awk 'NR!=1 || $1 !~ /^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp(256|384|521))$/ {exit 1} {print $1,$2}' "$3" > "$tmp/key.pub"
        ssh-keygen -lf "$tmp/key.pub" >/dev/null
        uid=10001
        shopt -s nullglob
        for file in "$root"/{clients,revoked}/*/uid; do
            used=$(cat "$file")
            if (( used >= uid )); then uid=$((used+1)); fi
        done
        (( uid <= 59999 ))
        echo "$uid" > "$tmp/uid"
        mv -T "$tmp" "$client"
        trap - EXIT
        ;;
    remove)
        [[ -d $client && ! -e $root/revoked/$name ]]
        mv -T "$client" "$root/revoked/$name"
        ;;
    *) echo "Uso: client.sh add NOME CHAVE.pub | remove NOME" >&2; exit 2 ;;
esac
running=$(docker compose ps -q sftp)
if [[ -n $running ]]; then
    docker compose up -d --force-recreate --wait --wait-timeout 60 sftp
fi
