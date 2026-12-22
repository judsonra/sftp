# language: pt
@issue_6 @imagem @alta @task
Funcionalidade: Manter a imagem Debian atualizada e validar o OpenSSH
  Cenário: Manter a imagem Debian atualizada e validar o OpenSSH
    Dado que há a base Bookworm já presente em master e uma versão Debian suportada candidata
    Quando a integração contínua construir a imagem candidata com atualizações de pacotes
    Então o relatório deve identificar a versão da base e confirmar a configuração do sshd e uma transferência SFTP
