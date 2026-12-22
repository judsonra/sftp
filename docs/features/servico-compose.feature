# language: pt
@issue_2 @compose @alta @feature
Funcionalidade: Subir o SFTP com Docker Compose
  Cenário: Subir o SFTP com Docker Compose
    Dado que há um host com Docker Compose e a configuração inicial pronta
    Quando eu executar "docker compose up -d --build"
    Então o serviço deve aceitar SFTP em 127.0.0.1 na porta 2222 por padrão e permitir configurar endereço e porta
