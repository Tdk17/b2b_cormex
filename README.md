# CormeX B2B

Aplicação web responsiva de vendas B2B da Genesys, construída em Flutter. A fundação segue separação por camadas e consome Cloud Functions versionadas do Parse.

## Início

1. Instale Flutter stable.
2. Copie config/dev.example.json para config/dev.json e configure a URL e o Application ID do Parse de desenvolvimento. Esses valores ficam no bundle; nunca coloque Master Key ou segredos nesse arquivo.
3. Execute flutter pub get e flutter run -d chrome --dart-define-from-file=config/dev.json.

O primeiro fluxo inclui login controlado pelo backend, navegação responsiva e listagens conectadas de clientes, produtos e pedidos. O token fica em memória nesta etapa; ao recarregar a página será necessário entrar novamente. O cadastro de cliente e os contratos de pedido dependem das classes e dos índices configurados no Back4App, descritos no repositório b2b_cormex_banco.

CRM, indicadores conectados, edição/confirmacão de pedido, importação CSV, integração ERP e persistência da sessão serão implementados em incrementos seguintes. As telas de CRM e indicadores ainda não apresentam dados reais.
