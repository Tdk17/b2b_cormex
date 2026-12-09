# Arquitetura do frontend

- lib/Src/App: composição e identidade visual.
- lib/Src/Core: configuração, transporte, endpoints e roteamento compartilhados.
- lib/Src/Features: módulos de produto organizados por domínio; cada módulo deve evoluir para domain, data e presentation quando tiver regra própria.
- lib/Src/Shared: componentes e modelos compartilhados quando existirem.

## Regras

- Flutter chama apenas Cloud Functions públicas versionadas (v1-domínio-ação).
- HttpManager concentra headers Parse, token de sessão, timeout e tradução de erros.
- O servidor define empresa, papel, carteira, preço e permissões. Navegação e ocultação de ações no cliente são apenas UX.
- Valores de produção devem vir da API; não usar dados demonstrativos como indicadores reais.
- Troca de empresa deve invalidar listas, seleção e respostas pendentes.
- Antes de habilitar gravações, autenticação e sessão precisam estar ligadas ao contrato do backend.
