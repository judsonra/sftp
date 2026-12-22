# language: pt
@issue_7 @seguranca @alta @feature
Funcionalidade: Adotar chave pública como autenticação padrão no Compose
  Cenário: Adotar chave pública como autenticação padrão no Compose
    Dado que há uma conta com apenas uma chave pública autorizada
    Quando eu testar o acesso com a chave correspondente, outra chave e uma senha
    Então apenas a chave correspondente deve abrir uma sessão SFTP
