# language: pt
@issue_15 @seguranca @media @feature
Funcionalidade: Permitir senha com hash para clientes autorizados
  Cenário: Permitir senha com hash para clientes autorizados
    Dado que há uma conta autorizada a usar senha por exceção e outra restrita a chave
    Quando eu configurar um hash por arquivo protegido e testar as duas contas com senha
    Então somente a conta autorizada deve aceitar a senha correta sem expor o hash em logs ou argumentos de processo
