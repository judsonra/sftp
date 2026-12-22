# SFTP com Docker Compose

O serviço usa OpenSSH em Debian Trixie. Por padrão, escuta em `127.0.0.1:2222` e aceita chaves públicas. Cada cliente acessa apenas sua própria raiz, com escrita em `entrada/` e leitura em `saida/`. A imagem mantém o modo legado de [atmoz/sftp](docs/upstream.md). As instruções abaixo usam o modo gerenciado pelo Compose.

## Primeira execução

Em Linux, use Docker Engine com Compose v2 ou superior, Bash, flock e o cliente OpenSSH. Execute na raiz do repositório. Substitua o caminho da chave pela **chave pública** recebida do cliente. A chave privada permanece com ele.

```bash
scripts/setup.sh
scripts/client.sh add cliente01 /caminho/cliente01.pub
docker compose up -d --build --wait
docker compose ps
ssh-keygen -lf state/host/ssh_host_ed25519_key.pub
```

Compare a impressão digital com a apresentada na conexão. Para testar com uma chave que você controla, execute no host do serviço:

```bash
sftp -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -P 2222 cliente01@127.0.0.1
```

Na sessão, use `put README.md entrada/README.md` e `ls entrada`. O operador pode disponibilizar arquivos em `state/data/cliente01/saida/` como root, com leitura para o grupo do diretório e sem escrita para o cliente.

## Configuração e operação

- Copie `.env.example` para `.env` se precisar mudar endereço, porta ou limites. Para acesso remoto selecione a interface pretendida e restrinja a origem no firewall. A rotação mantém até cinco arquivos de 10 MB.
- Para mudar o armazenamento, exporte `SFTP_STATE` no shell **antes de todos os comandos**, inclusive os scripts. Use um diretório exclusivo, por exemplo `export SFTP_STATE=/aplicacao/sftp/state`. Os scripts não carregam `.env`. O diretório padrão é `./state`.
- `scripts/setup.sh` preserva chaves existentes. Sem contas cadastradas o servidor recusa todos os acessos. Use nomes de cliente que não coincidam com contas do sistema.
- `scripts/client.sh remove cliente01` revoga o acesso e reserva o nome e o UID, preservando os dados. Alterações de cadastro com o serviço em execução recriam o container e interrompem sessões. Confirme a saúde depois de cada alteração.
- Use `docker compose logs --tail 100 sftp` para diagnóstico. O healthcheck faz uma negociação SSH. Execute `docker compose down` para parar o serviço sem remover os diretórios montados.

## Exceções de senha e Vault

Para habilitar senha em uma conta já cadastrada, salve um hash SHA-512 crypt ou yescrypt em `state/clients/cliente01/password.hash` com modo 0600. Por exemplo, `(umask 077 && openssl passwd -6 > state/clients/cliente01/password.hash)` solicita a senha interativamente. Remova o arquivo para voltar ao acesso exclusivo por chave.

Para Vault KV v2, configure `VAULT_ADDR` com HTTPS e certificado confiável, forneça um token de leitura restrita em `state/vault/token` com modo 0600 e crie o marcador vazio `state/clients/cliente01/vault`. O serviço lê o campo `password_hash` em `secret/data/sftp/cliente01` na inicialização. A falta de permissão ou de token impede a partida de todo o serviço, mesmo se houver hash local. Depois das mudanças execute `docker compose up -d --force-recreate --wait --wait-timeout 60`.

## Backup e restauração

Com GnuPG instalado, uma chave de destinatário confiável e a imagem construída, pare o serviço antes de copiar o estado. Use um arquivo novo e guarde a chave de descriptografia separadamente.

```bash
docker compose stop
scripts/backup.sh save /backup/sftp.tar.gpg ID_DA_CHAVE_GPG
docker compose start
```

Para restaurar em **outro ambiente**, construa a imagem e escolha um diretório inexistente. Use apenas backups de procedência conhecida.

```bash
export SFTP_STATE=/aplicacao/sftp/restaurado
docker compose build
scripts/backup.sh restore /backup/sftp.tar.gpg
scripts/setup.sh
docker compose up -d --wait
```

O backup inclui contas, hashes locais, revogações, chaves do servidor e dados. Reponha separadamente `.env`, o token do Vault e eventuais configurações externas antes de iniciar.

## Monitoramento e validação

Execute `scripts/metrics.sh` a cada minuto no host com acesso ao Docker. Grave a saída em um arquivo temporário e renomeie-o para `sftp.prom` no diretório do coletor textfile do Node Exporter. Carregue [as regras](monitoring/sftp.rules.yml) no Prometheus e configure o destinatário no Alertmanager. O limite inicial é 85% de ocupação.

Execute `tests/compose.sh` com OpenSSL, sshpass e GnuPG instalados. O teste cria um projeto isolado em porta aleatória com chaves e dados descartáveis. A CI roda em PRs. A publicação manual exige a branch master e o destino explícito `ghcr.io/judsonra/sftp`.

## Critérios de aceite em Gherkin

Cada arquivo em [docs/features](docs/features) descreve uma melhoria em português. O passo **Dado** prepara o contexto, **Quando** apresenta a ação e **Então** define o resultado observável. As tags permitem filtrar por issue, área, prioridade e tipo. O script de integração exercita os principais fluxos diretamente. Os arquivos Gherkin são especificações sem vínculo automático com o script.

| Issue | Tipo | Prioridade | Branch | Gherkin |
| --- | --- | --- | --- | --- |
| [#1 Remover credenciais dos logs de criação de usuários](https://github.com/judsonra/sftp/issues/1) | Bug | Alta | [`fix/ocultar-credenciais`](https://github.com/judsonra/sftp/tree/fix/ocultar-credenciais) | [Cenário](docs/features/ocultar-credenciais.feature) |
| [#2 Subir o SFTP com Docker Compose](https://github.com/judsonra/sftp/issues/2) | Feature | Alta | [`feat/servico-compose`](https://github.com/judsonra/sftp/tree/feat/servico-compose) | [Cenário](docs/features/servico-compose.feature) |
| [#3 Persistir a identidade SSH do servidor](https://github.com/judsonra/sftp/issues/3) | Feature | Alta | [`feat/chaves-host`](https://github.com/judsonra/sftp/tree/feat/chaves-host) | [Cenário](docs/features/chaves-host.feature) |
| [#4 Preservar arquivos dos clientes fora do container](https://github.com/judsonra/sftp/issues/4) | Feature | Alta | [`feat/dados-persistentes`](https://github.com/judsonra/sftp/tree/feat/dados-persistentes) | [Cenário](docs/features/dados-persistentes.feature) |
| [#5 Excluir segredos e dados locais do Git e do contexto Docker](https://github.com/judsonra/sftp/issues/5) | Bug | Alta | [`fix/excluir-segredos`](https://github.com/judsonra/sftp/tree/fix/excluir-segredos) | [Cenário](docs/features/excluir-segredos.feature) |
| [#6 Manter a imagem Debian atualizada e validar o OpenSSH](https://github.com/judsonra/sftp/issues/6) | Task | Alta | [`feat/base-debian`](https://github.com/judsonra/sftp/tree/feat/base-debian) | [Cenário](docs/features/base-debian.feature) |
| [#7 Adotar chave pública como autenticação padrão no Compose](https://github.com/judsonra/sftp/issues/7) | Feature | Alta | [`feat/autenticacao-chave`](https://github.com/judsonra/sftp/tree/feat/autenticacao-chave) | [Cenário](docs/features/autenticacao-chave.feature) |
| [#8 Restringir sessões SSH ao serviço SFTP](https://github.com/judsonra/sftp/issues/8) | Feature | Alta | [`feat/restricoes-sshd`](https://github.com/judsonra/sftp/tree/feat/restricoes-sshd) | [Cenário](docs/features/restricoes-sshd.feature) |
| [#9 Isolar clientes e controlar permissões de entrada e saída](https://github.com/judsonra/sftp/issues/9) | Feature | Alta | [`feat/isolamento-clientes`](https://github.com/judsonra/sftp/tree/feat/isolamento-clientes) | [Cenário](docs/features/isolamento-clientes.feature) |
| [#10 Limitar o espaço usado pelos logs do container](https://github.com/judsonra/sftp/issues/10) | Feature | Media | [`feat/rotacao-logs`](https://github.com/judsonra/sftp/tree/feat/rotacao-logs) | [Cenário](docs/features/rotacao-logs.feature) |
| [#11 Detectar indisponibilidade do servidor SSH](https://github.com/judsonra/sftp/issues/11) | Feature | Media | [`feat/healthcheck-sftp`](https://github.com/judsonra/sftp/tree/feat/healthcheck-sftp) | [Cenário](docs/features/healthcheck-sftp.feature) |
| [#12 Configurar limites de CPU, memória e processos](https://github.com/judsonra/sftp/issues/12) | Feature | Media | [`feat/limites-recursos`](https://github.com/judsonra/sftp/tree/feat/limites-recursos) | [Cenário](docs/features/limites-recursos.feature) |
| [#13 Automatizar a preparação inicial do ambiente](https://github.com/judsonra/sftp/issues/13) | Feature | Media | [`feat/preparar-ambiente`](https://github.com/judsonra/sftp/tree/feat/preparar-ambiente) | [Cenário](docs/features/preparar-ambiente.feature) |
| [#14 Automatizar criação e remoção de usuários SFTP](https://github.com/judsonra/sftp/issues/14) | Feature | Media | [`feat/gerenciar-usuarios`](https://github.com/judsonra/sftp/tree/feat/gerenciar-usuarios) | [Cenário](docs/features/gerenciar-usuarios.feature) |
| [#15 Permitir senha com hash para clientes autorizados](https://github.com/judsonra/sftp/issues/15) | Feature | Media | [`feat/senha-hash`](https://github.com/judsonra/sftp/tree/feat/senha-hash) | [Cenário](docs/features/senha-hash.feature) |
| [#16 Validar backup e restauração do serviço](https://github.com/judsonra/sftp/issues/16) | Feature | Media | [`feat/backup-restauracao`](https://github.com/judsonra/sftp/tree/feat/backup-restauracao) | [Cenário](docs/features/backup-restauracao.feature) |
| [#17 Testar autenticação, transferência e isolamento no Compose](https://github.com/judsonra/sftp/issues/17) | Task | Media | [`feat/testes-sftp`](https://github.com/judsonra/sftp/tree/feat/testes-sftp) | [Cenário](docs/features/testes-sftp.feature) |
| [#18 Adaptar os workflows de build e publicação ao fork](https://github.com/judsonra/sftp/issues/18) | Task | Media | [`feat/workflows-fork`](https://github.com/judsonra/sftp/tree/feat/workflows-fork) | [Cenário](docs/features/workflows-fork.feature) |
| [#19 Integrar o Vault de forma opcional](https://github.com/judsonra/sftp/issues/19) | Feature | Baixa | [`feat/integracao-vault`](https://github.com/judsonra/sftp/tree/feat/integracao-vault) | [Cenário](docs/features/integracao-vault.feature) |
| [#20 Monitorar disponibilidade e uso de disco](https://github.com/judsonra/sftp/issues/20) | Feature | Baixa | [`feat/monitoramento-sftp`](https://github.com/judsonra/sftp/tree/feat/monitoramento-sftp) | [Cenário](docs/features/monitoramento-sftp.feature) |
| [#21 Documentar o serviço e os critérios de aceite em português](https://github.com/judsonra/sftp/issues/21) | Task | Media | [`feat/documentacao-bdd`](https://github.com/judsonra/sftp/tree/feat/documentacao-bdd) | [Cenário](docs/features/documentacao-bdd.feature) |
