#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root=${SFTP_STATE:-./state}
running=$(docker compose ps -q sftp)
[[ -z $running ]] || { echo 'Pare o serviço antes da operação' >&2; exit 1; }
image=$(docker compose images -q sftp | head -1)
image=${image:-$(docker compose config --images)}
case "${1:-}" in
    save)
        [[ -d $root/clients && ! -e $2 ]]
        docker run --rm -v "$(realpath "$root"):/backup:ro" --entrypoint tar "$image" \
            --numeric-owner -C /backup -cf - host clients revoked data |
            gpg --batch --encrypt --recipient "$3" --output "$2"
        ;;
    restore)
        [[ ! -e $root ]] || { echo 'Use um destino novo' >&2; exit 1; }
        mkdir -p "$root"
        gpg --decrypt "$2" | docker run --rm -i -v "$(realpath "$root"):/backup" \
            --entrypoint tar "$image" --numeric-owner -C /backup -xpf -
        ;;
    *) echo 'Uso: backup.sh save ARQUIVO DESTINATARIO_GPG | restore ARQUIVO' >&2; exit 2 ;;
esac
