# language: pt
@issue_12 @compose @media @feature
Funcionalidade: Configurar limites de CPU, memória e processos
  Cenário: Configurar limites de CPU, memória e processos
    Dado que há limites definidos pelo operador para CPU, memória e PIDs
    Quando eu criar o serviço com Docker Compose
    Então a inspeção do container deve mostrar os três limites configurados e uma transferência de teste deve concluir
