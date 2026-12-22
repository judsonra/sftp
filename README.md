# SFTP com OpenSSH

Este fork de [atmoz/sftp](https://github.com/atmoz/sftp) usa o OpenSSH para transferir arquivos. Cada conta fica restrita ao próprio diretório por `chroot`. A raiz desse diretório pertence ao administrador. Use uma subpasta com permissão de escrita para receber arquivos.

**Estado atual** — A base [46a8b3d](https://github.com/judsonra/sftp/tree/46a8b3d) contém Dockerfiles para Debian e Alpine. O serviço gerenciado por Docker Compose está [em planejamento](https://github.com/judsonra/sftp/issues/2). Os cenários abaixo descrevem o comportamento esperado. As branches de implementação partem dessa base.

## Teste local com chave pública

Em Linux, execute os comandos na raiz do repositório com Docker e o cliente OpenSSH instalados. O exemplo usa uma chave temporária, publica a porta apenas em localhost e descarta os arquivos enviados ao encerrar o container. A chave privada fica fora do diretório de build.

```bash
docker build -t sftp-local:teste .
teste=$(mktemp -d)
ssh-keygen -q -t ed25519 -N '' -f "$teste/id_ed25519"

docker run --rm -d --name sftp-teste \
  -p 127.0.0.1:2222:22 \
  -v "$teste/id_ed25519.pub:/home/cliente/.ssh/keys/cliente.pub:ro" \
  sftp-local:teste cliente::10001:10001:entrada
```

Aguarde o SSH iniciar. Confira a impressão digital exibida pelo servidor antes de aceitar a conexão.

```bash
docker exec sftp-teste ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
sftp -P 2222 -i "$teste/id_ed25519" -o IdentitiesOnly=yes \
  -o HostKeyAlgorithms=ssh-ed25519 -o UserKnownHostsFile="$teste/known_hosts" cliente@127.0.0.1
```

Na sessão SFTP, envie um arquivo e confira a listagem.

```text
put README.md entrada/README.md
ls entrada
bye
```

Encerre o teste e apague apenas os arquivos temporários que ele criou.

```bash
docker stop sftp-teste
rm -f -- "${teste:?}/id_ed25519" "$teste/id_ed25519.pub" "$teste/known_hosts"
rmdir -- "$teste"
```

## Antes de usar em produção

- Use chaves públicas de clientes. A versão atual pode gravar a linha de cadastro completa nos logs, inclusive senhas e hashes. Acompanhe a [correção #1](https://github.com/judsonra/sftp/issues/1).
- Mantenha dados, configurações privadas e chaves do servidor fora do repositório e do contexto de build. Preserve as chaves de host ao recriar o container.
- Ajuste UID, GID e permissões das pastas montadas. O script atual não altera o proprietário de uma subpasta que já existe.
- Consulte a [documentação original em inglês](docs/upstream.md) para detalhes da imagem de origem. Os exemplos com senhas e os fluxos de publicação pertencem ao projeto original.

## Critérios de aceite em Gherkin

Cada arquivo em [docs/features](docs/features) descreve uma melhoria em português. O passo **Dado** prepara o contexto, **Quando** apresenta a ação e **Então** define o resultado observável. As tags permitem filtrar por issue, área, prioridade e tipo. Os cenários ainda precisam de implementações dos passos para rodar como testes automatizados.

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
