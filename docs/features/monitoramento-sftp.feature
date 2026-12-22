# language: pt
@issue_20 @operacao @baixa @feature
Funcionalidade: Monitorar disponibilidade e uso de disco
  Cenário: Monitorar disponibilidade e uso de disco
    Dado que há uma integração opcional com Prometheus ou Zabbix
    Quando o serviço ficar indisponível ou o disco atingir o limite configurado
    Então o operador deve receber um alerta que identifique a condição sem incluir dados dos clientes
