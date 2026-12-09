import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import '../../Core/http/http_manager.dart';
import '../../Core/theme/app_theme.dart';
import '../../Core/auth/auth_session.dart';
import '../customers/customers_page.dart';
import '../products/products_page.dart';
import '../orders/orders_page.dart';
import '../team/team_page.dart';
import '../prices/prices_page.dart';
import '../crm/crm_page.dart';
import '../indicators/indicators_page.dart';
import '../data_transfer/data_transfer_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.section});
  final String section;

  static const _items = [
    _NavItem('Visão geral', 'dashboard', Icons.grid_view_rounded),
    _NavItem('Clientes', 'customers', Icons.business_outlined),
    _NavItem('Produtos', 'products', Icons.inventory_2_outlined),
    _NavItem('Pedidos', 'orders', Icons.receipt_long_outlined),
    _NavItem('CRM', 'crm', Icons.account_tree_outlined),
    _NavItem('Preços', 'prices', Icons.price_change_outlined),
    _NavItem('Equipe', 'team', Icons.groups_outlined),
    _NavItem('CRM', 'crm', Icons.account_tree_outlined),
    _NavItem('Indicadores', 'indicators', Icons.insights_outlined),
    _NavItem('Importar / Exportar', 'data_transfer', Icons.swap_vert_rounded),
  ];

  String get _title => switch (section) {
    'customers' => 'Clientes', 'products' => 'Produtos', 'orders' => 'Pedidos',
    'prices' => 'Preços e condições', 'team' => 'Equipe e acesso',
    'data_transfer' => 'Importação e exportação', 'crm' => 'CRM e oportunidades',
    'indicators' => 'Indicadores', _ => 'Visão geral',
  };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 960;
    return Scaffold(
      drawer: wide ? null : Drawer(child: _Sidebar(section: section)),
      body: Row(children: [
        if (wide) SizedBox(width: 248, child: _Sidebar(section: section)),
        Expanded(child: Column(children: [
          _Topbar(title: _title),
          Expanded(child: switch (section) {
            'dashboard' => const _Overview(),
            'customers' => const CustomersPage(),
            'products' => const ProductsPage(),
            'orders' => const OrdersPage(),
            'prices' => const PricesPage(),
            'team' => const TeamPage(),
            'crm' => const CrmPage(),
            'indicators' => const IndicatorsPage(),
            'data_transfer' => const DataTransferPage(),
            _ => _ModuleLanding(title: _title, section: section),
          }),
        ])),
      ]),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.section});
  final String section;

  @override
  Widget build(BuildContext context) => Container(
    color: AppTheme.navy,
    child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(22, 24, 18, 28),
        child: Row(children: [
          Icon(Icons.hexagon_rounded, color: AppTheme.gold, size: 30),
          SizedBox(width: 11),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CormeX', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
            Text('B2B COMERCIAL', style: TextStyle(color: Color(0xFF9AABC3), fontSize: 10, letterSpacing: 1.5)),
          ]),
        ]),
      ),
      for (final item in DashboardPage._items)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: _NavigationButton(item: item, active: section == item.route),
        ),
      const Spacer(),
      const Divider(color: Color(0xFF29364A), indent: 18, endIndent: 18),
      const ListTile(
        leading: CircleAvatar(backgroundColor: Color(0xFF24344C),
            child: Icon(Icons.person_outline, color: Colors.white)),
        title: Text('Ambiente de desenvolvimento', style: TextStyle(color: Colors.white, fontSize: 12)),
        subtitle: Text('Empresa piloto', style: TextStyle(color: Color(0xFF9AABC3), fontSize: 11)),
      ),
      const SizedBox(height: 12),
    ])),
  );
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({required this.item, required this.active});
  final _NavItem item;
  final bool active;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () => context.go('/${item.route}'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1D2E49) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: active ? const Border(left: BorderSide(color: AppTheme.gold, width: 3)) : null,
      ),
      child: Row(children: [
        Icon(item.icon, size: 19, color: active ? AppTheme.gold : const Color(0xFFAAB6C8)),
        const SizedBox(width: 12),
        Text(item.label, style: TextStyle(color: active ? Colors.white : const Color(0xFFC5CFDD),
            fontWeight: active ? FontWeight.w600 : FontWeight.w400, fontSize: 13)),
      ]),
    ),
  );
}

class _Topbar extends StatelessWidget {
  const _Topbar({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Container(
    height: 76, padding: const EdgeInsets.symmetric(horizontal: 24),
    decoration: const BoxDecoration(color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFE7EBF2)))),
    child: Row(children: [
      if (MediaQuery.sizeOf(context).width < 960)
        Builder(builder: (context) => IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(), icon: const Icon(Icons.menu_rounded))),
      Expanded(child: Text(title, style: const TextStyle(color: AppTheme.ink,
          fontSize: 18, fontWeight: FontWeight.w700))),
      IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
      IconButton(
        tooltip: 'Sair',
        onPressed: () {
          AuthSession.clear();
          GetIt.I<HttpManager>().setSessionToken(null);
          context.go('/login');
        },
        icon: const Icon(Icons.logout_rounded),
      ),
      const SizedBox(width: 8),
      const CircleAvatar(radius: 17, backgroundColor: Color(0xFFEAF0FC),
        child: Icon(Icons.person, size: 18, color: AppTheme.blue)),
    ]),
  );
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(28), children: [
    const Text('Painel comercial', style: TextStyle(fontSize: 25,
        fontWeight: FontWeight.w800, color: AppTheme.ink)),
    const SizedBox(height: 6),
    const Text('Acompanhe vendas, carteira e oportunidades da sua empresa.',
        style: TextStyle(color: AppTheme.muted)),
    const SizedBox(height: 24),
    const Wrap(spacing: 16, runSpacing: 16, children: [
      _MetricCard(title: 'Vendas confirmadas', value: '—',
          detail: 'Conecte o ambiente Parse', icon: Icons.trending_up),
      _MetricCard(title: 'Pedidos em aberto', value: '—',
          detail: 'Orçamentos e rascunhos', icon: Icons.receipt_long),
      _MetricCard(title: 'Oportunidades', value: '—',
          detail: 'Funil comercial', icon: Icons.filter_alt_outlined),
      _MetricCard(title: 'Clientes na carteira', value: '—',
          detail: 'Escopo da empresa', icon: Icons.groups_outlined),
    ]),
    const SizedBox(height: 22),
    Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('Primeiros passos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        SizedBox(height: 16),
        _SetupRow(number: '01', title: 'Configure a empresa e equipe',
            text: 'Defina papéis e vínculos de acesso no servidor.'),
        _SetupRow(number: '02', title: 'Cadastre clientes e catálogo',
            text: 'Importe ou cadastre os dados do piloto.'),
        _SetupRow(number: '03', title: 'Monte um orçamento',
            text: 'O servidor valida preço e condições antes da confirmação.'),
      ],
    ))),
  ]);
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, required this.detail, required this.icon});
  final String title, value, detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(width: 250, child: Card(
    child: Padding(padding: const EdgeInsets.all(18), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(title, style: const TextStyle(color: AppTheme.muted, fontSize: 12))),
          Icon(icon, color: AppTheme.blue, size: 19),
        ]),
        const SizedBox(height: 14),
        Text(value, style: const TextStyle(color: AppTheme.ink, fontSize: 27, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(detail, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
      ],
    )),
  ));
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({required this.number, required this.title, required this.text});
  final String number, title, text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(number, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.w800)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
      ])),
    ]),
  );
}

class _ModuleLanding extends StatelessWidget {
  const _ModuleLanding({required this.title, required this.section});
  final String title, section;

  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: Padding(padding: const EdgeInsets.all(24), child: Card(
      child: Padding(padding: const EdgeInsets.all(28), child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          Icon(_icon, color: AppTheme.blue, size: 36),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Este módulo está preparado na navegação. A consulta e as ações serão habilitadas após conectar a API Parse do ambiente.',
              textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, height: 1.5)),
          const SizedBox(height: 16),
          const Chip(label: Text('Fundação do piloto')),
        ],
      )),
    )),
  ));

  IconData get _icon => switch (section) {
    'customers' => Icons.business_outlined, 'products' => Icons.inventory_2_outlined,
    'orders' => Icons.receipt_long_outlined, 'crm' => Icons.account_tree_outlined,
    'indicators' => Icons.insights_outlined, _ => Icons.grid_view_rounded,
  };
}

class _NavItem {
  const _NavItem(this.label, this.route, this.icon);
  final String label, route;
  final IconData icon;
}
