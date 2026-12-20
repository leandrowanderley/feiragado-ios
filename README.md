# feiragado-ios

App de iPhone do Feira Gado em SwiftUI (iOS 17 ou mais novo), com telas de conteúdo vindas do servidor (SDUI).

## Rodar
1. `xcodegen generate` (o .xcodeproj é gerado e não vai para o git).
2. Abrir FeiraGado.xcodeproj e escolher o esquema FeiraGado-Mock (porta 3001) ou FeiraGado-Back (porta 8080).
3. Na primeira vez, o Xcode pede para confiar no plugin OpenAPIGenerator.

## Contrato
`scripts/sincronizar-contrato.sh` copia o contrato da main de ../feiragado-back e compila, o que regenera o cliente.

## Validar
`xcodebuild -project FeiraGado.xcodeproj -scheme FeiraGado-Mock -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -skipPackagePluginValidation build test`

iPhone série Pro e iPhone SE, modo escuro e texto grande.

## Testes de interface
Exigem o mock ou o back no ar e o preenchimento automático de senhas desligado no simulador (Ajustes, Geral, Preenchimento Automático).
