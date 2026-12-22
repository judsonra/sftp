# language: pt
@issue_3 @armazenamento @alta @feature
Funcionalidade: Persistir a identidade SSH do servidor
  Cenário: Persistir a identidade SSH do servidor
    Dado que há um servidor com chaves Ed25519 e RSA geradas no primeiro uso
    Quando eu recriar o container sem apagar as chaves
    Então as impressões digitais devem permanecer iguais e as chaves privadas devem ter permissão 0600
