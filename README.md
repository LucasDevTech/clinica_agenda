# Clínica Agenda

App de agenda para uma clínica de arteterapia, feito para quem trabalha lá: dá para ver os profissionais, os clientes de cada um e os atendimentos marcados no calendário.

**Site no ar:** https://LucasDevTech.github.io/clinica_agenda/

## O que o app faz

- **Início:** resumo com a data de hoje, contadores e os próximos atendimentos.
- **Profissionais:** cadastro com área de atuação, disponibilidade e uma cor própria.
- **Calendário:** agendamentos marcados com a cor do profissional responsável. Ao tocar em um dia, aparece a lista daquele dia.
- **Clientes:** cadastro com telefone, e-mail e observações, sempre ligado a um profissional.

## Como foi feito

- Flutter (Dart)
- Banco de dados local com SQLite (`sqflite`; na web, `sqflite_common_ffi_web`)
- Calendário com `table_calendar`
- Site publicado no GitHub Pages por GitHub Actions

## Banco de dados

O banco é local, então não existe servidor nem login. Os dados ficam no próprio aparelho (ou no navegador, na versão web) e não são compartilhados entre dispositivos (por enquanto).

## Limitações

- A foto do profissional ainda não foi implementada.
- Os dados não são sincronizados entre aparelhos.
- A versão para Android ainda não foi testada.

## Autor

LucasDevTech
Phvicent2026
