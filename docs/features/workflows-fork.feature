# language: pt
@issue_18 @ci @media @task
Funcionalidade: Adaptar os workflows de build e publicação ao fork
  Cenário: Adaptar os workflows de build e publicação ao fork
    Dado que há um pull request sem acesso a credenciais de publicação
    Quando o GitHub Actions executar o fluxo de validação
    Então a imagem deve ser testada sem publicar artefatos em registries e a publicação deve exigir um destino explícito do fork
