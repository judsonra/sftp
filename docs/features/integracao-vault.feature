# language: pt
@issue_19 @seguranca @baixa @feature
Funcionalidade: Integrar o Vault de forma opcional
  Cenário: Integrar o Vault de forma opcional
    Dado que há um ambiente com Vault habilitado e uma identidade de acesso restrito
    Quando o serviço solicitar a configuração protegida e o Vault negar acesso
    Então a inicialização deve falhar sem expor segredos e sem recorrer a credenciais padrão
