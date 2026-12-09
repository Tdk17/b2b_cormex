# CormeX B2B

Aplicação web responsiva em Flutter para operação de vendas B2B. O front consome Cloud Functions versionadas do Parse/Back4App; toda autorização e cálculo comercial devem ser repetidos no servidor.

## Como executar

1. Instale Flutter stable.
2. Copie `config/dev.example.json` para `config/dev.json` e configure URL e Application ID do Parse de desenvolvimento.
3. Execute `flutter pub get` e `flutter run -d chrome --dart-define-from-file=config/dev.json`.

Nunca coloque Master Key nem segredos de integração em arquivos Flutter.

## Fluxos do piloto implementados

- Cadastro inicial de empresa e proprietário, login e saída.
- Clientes, contatos, endereços, carteira e histórico.
- Produtos e preços por tabela, políticas de desconto e condições de pagamento.
- Orçamentos com vários produtos, simulação no servidor, confirmação e cancelamento.
- CRM básico com funil, oportunidades, atividades e indicadores.
- Importação CSV de clientes/produtos com erros por linha e exportação de pedidos.
- Equipe e papéis.

O proprietário cria a conta da empresa. Vendedores entram por convite do administrador, com usuário já existente no Parse. A loja B2B para compradores finais não faz parte deste piloto.

## Organização

O app segue `Src/App`, `Src/Core`, `Src/Features` e `Src/Shared`. Transporte, endpoints, configuração, tema, autenticação e registro de dependências ficam em Core. Cada módulo tem sua tela em `Features/<módulo>/presentation`; a autenticação também separa os contratos de domínio e o repositório remoto em `domain` e `data`. As camadas de domínio, dados e controllers dos outros módulos devem permanecer como padrão de evolução para retirar regras e chamadas HTTP das páginas.

## Backend e publicação

O código do Parse, contratos, proposta de esquema e passos de publicação estão em [b2b_cormex_banco](https://github.com/Tdk17/b2b_cormex_banco). Configure apps Parse isolados para dev, QA e produção. O deploy do site ocorre pelo workflow do GitHub Pages após o build web. Para conectar o app, configure as variáveis de Actions `PARSE_SERVER_URL` e `PARSE_APPLICATION_ID` no repositório e execute o workflow novamente; sem elas, a interface abre, mas não consegue autenticar nem gravar dados.
