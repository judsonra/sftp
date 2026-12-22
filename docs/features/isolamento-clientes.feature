# language: pt
@issue_9 @usuarios @alta @feature
Funcionalidade: Isolar clientes e controlar permissões de entrada e saída
  Cenário: Isolar clientes e controlar permissões de entrada e saída
    Dado que há dois clientes com UIDs distintos e diretórios entrada e saida
    Quando o primeiro tentar enviar, baixar e apagar arquivos nos dois ambientes
    Então ele deve escrever em sua entrada, apenas ler sua saida e nunca acessar arquivos do outro cliente
