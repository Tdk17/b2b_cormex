# CormeX B2B

Aplicação web responsiva de vendas B2B da Genesys. O frontend segue Flutter com separação por camadas e consome exclusivamente Cloud Functions versionadas do Parse.

## Início

1. Instale Flutter stable.
2. Copie `config/dev.example.json` para `config/dev.json` e informe a URL e o Application ID do Parse de desenvolvimento. Esses valores são públicos no bundle; nunca coloque Master Key ou segredos nesse arquivo.
3. Execute `flutter pub get` e `flutter run -d chrome --dart-define-from-file=config/dev.json`.

O primeiro incremento entrega a fundação visual, navegação e transporte Parse. A API e as classes precisam ser publicadas/configuradas no Back4App antes de liberar operações autenticadas.
