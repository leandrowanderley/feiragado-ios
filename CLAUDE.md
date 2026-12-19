# feiragado-ios

Donos: agentes ios e design-ios (DesignSystem e SDUI/Componentes); testes de UI são do qa. Regras gerais em ../CLAUDE.md, layout em ../docs/arquitetura.md.

- Swift 6, SwiftUI, iOS 17 ou mais novo, @Observable, async/await, projeto por XcodeGen.
- O servidor manda só dados e componentes que já existem no app, com lista fechada de ações.
- Alvo de toque de pelo menos 44 pt, Dynamic Type até tamanhos de acessibilidade, modo escuro.
- Branch fg-NNN-descricao, commits tipo(FG-NNN): resumo, sem coautor. PR no GitHub.
- Nunca leia nem mostre .env nem *.xcconfig.local.
