# language: pt
@issue_14 @usuarios @media @feature
Funcionalidade: Automatizar criação e remoção de usuários SFTP
  Cenário: Automatizar criação e remoção de usuários SFTP
    Dado que há uma chave pública válida e um identificador de cliente livre
    Quando eu cadastrar o cliente, enviar um arquivo e revogar seu acesso pelos scripts administrativos
    Então novas conexões devem ser recusadas após a revogação e os arquivos enviados devem permanecer intactos
