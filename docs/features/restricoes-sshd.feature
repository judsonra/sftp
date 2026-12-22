# language: pt
@issue_8 @seguranca @alta @feature
Funcionalidade: Restringir sessões SSH ao serviço SFTP
  Cenário: Restringir sessões SSH ao serviço SFTP
    Dado que há um usuário autenticado com chave válida
    Quando ele tentar abrir shell, terminal, encaminhamento de porta e sessão SFTP
    Então somente a sessão SFTP deve funcionar e o acesso como root deve ser recusado
