# language: pt
@issue_10 @operacao @media @feature
Funcionalidade: Limitar o espaço usado pelos logs do container
  Cenário: Limitar o espaço usado pelos logs do container
    Dado que há um serviço configurado com rotação de 10 MB e limite de cinco arquivos
    Quando a saída do container ultrapassar seis arquivos de log
    Então o Docker deve conservar no máximo cinco arquivos e o serviço deve continuar disponível
