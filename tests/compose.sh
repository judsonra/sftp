#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
umask 077
export COMPOSE_PROJECT_NAME="sftptest$$" SFTP_STATE="$tmp/state" SFTP_PORT=0 SFTP_BIND_IP=127.0.0.1
export COMPOSE_FILE="$PWD/docker-compose.yml" COMPOSE_DISABLE_ENV_FILE=1
cleanup() {
    docker compose down --timeout 3
    docker run --rm -v "$tmp:/scratch" --entrypoint chown "$image" -R "$(id -u):$(id -g)" /scratch
    rm -rf -- "$tmp"
}
docker compose build
image=$(docker compose config --images)
trap cleanup EXIT
if docker run --rm --entrypoint create-sftp-user "$image" 'invalid:secret-canary:baduid' >"$tmp/log" 2>&1; then exit 1; fi
grep -q 'Invalid UID' "$tmp/log"
if grep -q secret-canary "$tmp/log"; then exit 1; fi
docker run --rm --entrypoint cat "$image" /etc/os-release
scripts/setup.sh
fp=$(ssh-keygen -lf "$SFTP_STATE/host/ssh_host_ed25519_key.pub")
scripts/setup.sh
[[ $fp == "$(ssh-keygen -lf "$SFTP_STATE/host/ssh_host_ed25519_key.pub")" ]]
for u in ana bia; do
    ssh-keygen -q -t ed25519 -N '' -f "$tmp/$u"
    scripts/client.sh add "$u" "$tmp/$u.pub"
done
password=$(openssl rand -hex 16)
printf '%s\n' "$password" | openssl passwd -6 -stdin > "$SFTP_STATE/clients/bia/password.hash"
docker compose up -d --wait --wait-timeout 40
port() { docker compose port sftp 22 | cut -d: -f2; }
opts=(-F /dev/null -o IdentitiesOnly=yes -o HostKeyAlias=sftp-test -o UserKnownHostsFile="$tmp/known" -o HostKeyAlgorithms=ssh-ed25519)
awk '{print "sftp-test",$1,$2}' "$SFTP_STATE/host/ssh_host_ed25519_key.pub" > "$tmp/known"
transfer() { sftp "${opts[@]}" -b - -P "$(port)" -i "$tmp/$1" "$2@127.0.0.1"; }
reject() {
    if "$@" >"$tmp/error" 2>&1; then echo "Operação deveria falhar" >&2; exit 1; fi
}
scripts/metrics.sh > "$tmp/metrics"
grep -qx 'sftp_healthy 1' "$tmp/metrics"
grep -q '^sftp_disk_used_percent ' "$tmp/metrics"
docker inspect -f '{{.HostConfig.NanoCpus}} {{.HostConfig.Memory}} {{.HostConfig.PidsLimit}} {{.HostConfig.LogConfig.Config}}' "$(docker compose ps -q sftp)"
transfer ana ana <<< 'put README.md entrada/check'
transfer bia bia <<< 'ls entrada'
reject transfer bia ana <<< 'ls'
reject transfer bia bia <<< 'get ../ana/entrada/check /dev/null'
reject scripts/metrics.sh > "$tmp/metrics"
grep -qx 'sftp_healthy 1' "$tmp/metrics"
grep -q '^sftp_disk_used_percent ' "$tmp/metrics"
docker inspect -f '{{.HostConfig.NanoCpus}} {{.HostConfig.Memory}} {{.HostConfig.PidsLimit}} {{.HostConfig.LogConfig.Config}}' "$(docker compose ps -q sftp)"
transfer ana ana <<< 'put README.md saida/check'
reject transfer ana root <<< 'ls'
pass_login() {
    SSHPASS=$password sshpass -e sftp "${opts[@]}" -o PreferredAuthentications=password -P "$(port)" "$1@127.0.0.1" <<< 'ls'
}
pass_login bia
reject pass_login ana
docker compose up -d --force-recreate --wait --wait-timeout 40
transfer ana ana <<< "get entrada/check $tmp/download"
cmp README.md "$tmp/download"
scripts/client.sh remove ana
reject transfer ana ana <<< 'ls'
transfer bia bia <<< 'ls entrada'
docker compose exec -T sftp test -s /srv/clients/ana/entrada/check
echo "OK: autenticação, isolamento, persistência e revogação"

docker compose stop sftp
export GNUPGHOME="$tmp/gnupg"
mkdir -m 700 "$GNUPGHOME"
gpg --batch --pinentry-mode loopback --passphrase '' --quick-generate-key sftp@example.invalid rsa2048 encr 1d
scripts/backup.sh save "$tmp/archive.gpg" sftp@example.invalid
export SFTP_STATE="$tmp/restored"
scripts/backup.sh restore "$tmp/archive.gpg"
scripts/setup.sh
docker compose up -d --force-recreate --wait --wait-timeout 40
transfer bia bia <<< 'ls entrada'
docker compose exec -T sftp cat /srv/clients/ana/entrada/check | cmp README.md -
echo "OK: restauração e identidade SSH"
docker compose stop sftp
touch "$SFTP_STATE/clients/bia/vault"
reject docker compose run --rm --no-deps -T sftp
grep -q 'Vault indisponível' "$tmp/error"
echo 'OK: Vault obrigatório sem fallback local'
