# language: pt
@issue_11 @operacao @media @feature
Funcionalidade: Detectar indisponibilidade do servidor SSH
  Cenário: Detectar indisponibilidade do servidor SSH
    Dado que há um container em execução com o processo principal ativo
    Quando a porta SSH deixar de responder durante o número configurado de tentativas
    Então o estado deve mudar para unhealthy e voltar a healthy após a recuperação do protocolo SSH
