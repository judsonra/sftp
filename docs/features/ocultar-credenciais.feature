# language: pt
@issue_1 @seguranca @alta @bug
Funcionalidade: Remover credenciais dos logs de criação de usuários
  Cenário: Remover credenciais dos logs de criação de usuários
    Dado que há uma configuração de teste com senha, hash e uma linha inválida
    Quando o serviço processar as contas e registrar o erro
    Então os logs devem indicar o campo inválido sem revelar senhas, hashes ou a linha completa
