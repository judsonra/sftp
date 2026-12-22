# language: pt
@issue_5 @seguranca @alta @bug
Funcionalidade: Excluir segredos e dados locais do Git e do contexto Docker
  Cenário: Excluir segredos e dados locais do Git e do contexto Docker
    Dado que há arquivos fictícios em .env, secrets/, keys/ e data/ e modelos sem credenciais
    Quando eu verificar os arquivos ignorados pelo Git e o contexto enviado ao build
    Então os arquivos privados devem ficar fora de ambos e os modelos devem continuar disponíveis no Git
