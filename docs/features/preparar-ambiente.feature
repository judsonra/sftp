# language: pt
@issue_13 @operacao @media @feature
Funcionalidade: Automatizar a preparação inicial do ambiente
  Cenário: Automatizar a preparação inicial do ambiente
    Dado que há um diretório de instalação com configuração local
    Quando eu executar scripts/setup.sh duas vezes
    Então os diretórios e permissões devem estar prontos sem substituir configurações, dados ou chaves existentes
