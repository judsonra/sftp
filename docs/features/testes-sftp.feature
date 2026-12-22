# language: pt
@issue_17 @ci @media @task
Funcionalidade: Testar autenticação, transferência e isolamento no Compose
  Cenário: Testar autenticação, transferência e isolamento no Compose
    Dado que há um ambiente descartável com dois clientes de teste
    Quando a integração contínua subir o Compose e executar os testes SFTP
    Então o upload e o download devem preservar o conteúdo e o acesso cruzado deve falhar antes da limpeza do ambiente
