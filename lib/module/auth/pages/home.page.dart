import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/auth/pages/login.page.dart';
import 'package:prontaentrega/module/auth/pages/register_custumer.page.dart';
import 'package:prontaentrega/module/auth/pages/register_distributor.page.dart';
import 'package:prontaentrega/module/shell/custumer_shell.page.dart';
import 'package:prontaentrega/module/shell/distributor_shell.page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _enterDemo(BuildContext context, String role) {
    Session.token = 'demo-token';
    Session.userType = role;
    Session.userId = 'demo';
    Session.userName =
        role == 'distributor' ? 'Distribuidora Demo' : 'Cliente Demo';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => role == 'distributor'
            ? const DistributorShellPage()
            : const CustumerShellPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.local_shipping_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('ProntaEntrega'),
          ],
        ),
        actions: mobile
            ? null
            : [
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginPage(role: 'custumer'),
                    ),
                  ),
                  child: const Text('Entrar'),
                ),
                const SizedBox(width: 8),
              ],
      ),
      body: ListView(
        children: [
          _Hero(
            onCustumer: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RegisterCustumerPage(),
              ),
            ),
            onDistributor: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RegisterDistributorPage(),
              ),
            ),
          ),
          SizedBox(height: mobile ? 24 : 32),
          const _SectionTitle(
            title: 'Por que escolher a ProntaEntrega?',
            subtitle:
                'Conectamos mercados e distribuidoras de forma simples e direta.',
          ),
          const SizedBox(height: 18),
          const _BenefitsGrid(),
          SizedBox(height: mobile ? 28 : 36),
          _LoginPanel(
            onCustumer: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginPage(role: 'custumer'),
              ),
            ),
            onDistributor: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginPage(role: 'distributor'),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _DemoFooter(
            onCustumer: () => _enterDemo(context, 'custumer'),
            onDistributor: () => _enterDemo(context, 'distributor'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final VoidCallback onCustumer;
  final VoidCallback onDistributor;
  const _Hero({required this.onCustumer, required this.onDistributor});

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.navy, Color(0xFF13476A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        mobile ? 18 : 24,
        mobile ? 32 : 48,
        mobile ? 18 : 24,
        mobile ? 32 : 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Text(
                  'Plataforma B2B',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
              ),
              SizedBox(height: mobile ? 14 : 18),
              Text(
                'Conecte mercados e distribuidoras em poucos cliques',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: mobile ? 22 : 32,
                  height: 1.18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: mobile ? 10 : 14),
              Text(
                'Cadastre produtos, gerencie sedes e finalize pedidos com agilidade.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: mobile ? 13 : 15,
                  height: 1.5,
                ),
              ),
              SizedBox(height: mobile ? 20 : 26),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: onCustumer,
                    icon: const Icon(Icons.storefront_rounded),
                    label: const Text('Sou cliente'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onDistributor,
                    icon: const Icon(Icons.local_shipping_rounded,
                        color: Colors.white),
                    label: const Text(
                      'Sou distribuidora',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.6)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _BenefitsGrid extends StatelessWidget {
  const _BenefitsGrid();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Agilidade', Icons.flash_on_rounded,
          'Negocie produtos sem fricção e feche pedidos em minutos.'),
      ('Estoque', Icons.inventory_2_rounded,
          'Visualize e ajuste estoques por sede em tempo real.'),
      ('Centralização', Icons.hub_rounded,
          'Tudo em uma única plataforma para fornecedores e compradores.'),
      ('Logística', Icons.route_rounded,
          'Cálculo automático de frete e previsão de entrega.'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: LayoutBuilder(
            builder: (context, c) {
              final cols = responsiveColumns(c.maxWidth,
                  small: 1, medium: 2, large: 4, xlarge: 4);
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: cols == 1 ? 2.4 : (cols == 2 ? 1.4 : 1.05),
                children: items
                    .map((it) => _BenefitCard(
                          title: it.$1,
                          icon: it.$2,
                          text: it.$3,
                        ))
                    .toList(),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String text;
  const _BenefitCard({
    required this.title,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.check, color: AppColors.primary, size: 20),
            ),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  final VoidCallback onCustumer;
  final VoidCallback onDistributor;
  const _LoginPanel({required this.onCustumer, required this.onDistributor});

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(mobile ? 18 : 22),
              child: Column(
                children: [
                  Text(
                    'Já tem conta?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Acesse sua área e continue de onde parou.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  if (mobile)
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: onCustumer,
                            child: const Text('Entrar como Cliente'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: onDistributor,
                            child: const Text('Entrar como Distribuidora'),
                          ),
                        ),
                      ],
                    )
                  else
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ElevatedButton(
                          onPressed: onCustumer,
                          child: const Text('Entrar como Cliente'),
                        ),
                        OutlinedButton(
                          onPressed: onDistributor,
                          child: const Text('Entrar como Distribuidora'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoFooter extends StatelessWidget {
  final VoidCallback onCustumer;
  final VoidCallback onDistributor;
  const _DemoFooter({required this.onCustumer, required this.onDistributor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  'Modo demonstração',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Explore o sistema sem autenticação enquanto a API de segurança estiver offline.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: onCustumer,
                      icon: const Icon(Icons.storefront_rounded, size: 18),
                      label: const Text('Telas do Cliente'),
                    ),
                    TextButton.icon(
                      onPressed: onDistributor,
                      icon: const Icon(Icons.local_shipping_rounded, size: 18),
                      label: const Text('Telas da Distribuidora'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
