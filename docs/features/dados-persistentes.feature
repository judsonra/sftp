# language: pt
@issue_4 @armazenamento @alta @feature
Funcionalidade: Preservar arquivos dos clientes fora do container
  Cenário: Preservar arquivos dos clientes fora do container
    Dado que há um cliente que enviou um arquivo para entrada
    Quando eu recriar o serviço com o mesmo diretório de dados configurável
    Então o cliente deve recuperar o arquivo com o mesmo conteúdo e proprietário
