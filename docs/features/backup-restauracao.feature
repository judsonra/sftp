# language: pt
@issue_16 @armazenamento @media @feature
Funcionalidade: Validar backup e restauração do serviço
  Cenário: Validar backup e restauração do serviço
    Dado que há um conjunto de arquivos, configurações e chaves do servidor
    Quando eu restaurar uma cópia protegida em ambiente isolado
    Então os arquivos devem manter conteúdo e permissões e o servidor deve apresentar a mesma identidade SSH
