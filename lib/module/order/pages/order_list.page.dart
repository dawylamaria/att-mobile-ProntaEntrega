import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/order/order.controller.dart';
import 'package:prontaentrega/module/order/order.model.dart';
import 'package:prontaentrega/module/order/pages/invoice.page.dart';

class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key});

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  List<OrderModel> orders = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final list = Session.userType == 'distributor'
          ? await OrderController.listForDistributor()
          : await OrderController.listForCustumer();
      if (!mounted) return;
      setState(() => orders = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _ship(OrderModel o) async {
    try {
      await OrderController.ship(o);
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _confirmDelivery(OrderModel o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar entrega'),
        content: const Text(
            'Você confirma que recebeu este pedido?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await OrderController.markDelivered(o);
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _cancel(OrderModel o) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar pedido'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Informe o motivo do cancelamento para que o cliente entenda.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Cancelar pedido'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await OrderController.cancel(o, controller.text);
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDistributor = Session.userType == 'distributor';
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetch,
              child: orders.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(40),
                      children: [
                        const SizedBox(height: 80),
                        Icon(Icons.receipt_long_outlined,
                            size: 52,
                            color: AppColors.textMuted
                                .withValues(alpha: 0.6)),
                        const SizedBox(height: 12),
                        Text(
                          'Nenhum pedido por aqui',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isDistributor
                              ? 'Os pedidos recebidos aparecerão aqui.'
                              : 'Encontre produtos e faça seu primeiro pedido.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    )
                  : LayoutBuilder(
                      builder: (context, c) {
                        if (c.maxWidth < Breakpoints.md) {
                          return ResponsiveCenter(
                            maxWidth: 600,
                            padding:
                                const EdgeInsets.fromLTRB(12, 12, 12, 24),
                            child: ListView.separated(
                              itemCount: orders.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) =>
                                  _orderCard(orders[index], isDistributor),
                            ),
                          );
                        }
                        return ResponsiveCenter(
                          maxWidth: 1000,
                          padding:
                              const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          child: GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 320,
                            ),
                            itemCount: orders.length,
                            itemBuilder: (context, index) =>
                                _orderCard(orders[index], isDistributor),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _orderCard(OrderModel o, bool isDistributor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_outlined,
                      color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.productName ?? 'Pedido',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        isDistributor
                            ? 'Cliente: ${o.custumerName}'
                            : 'Distribuidora: ${o.distributorName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'R\$ ${o.totalValue.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _statusChip(o.status),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(Icons.confirmation_number_outlined,
                    'Qtd ${o.productQuantity}'),
                _chip(Icons.local_shipping_outlined,
                    'Frete R\$ ${o.deliveryCost.toStringAsFixed(2)}'),
                _chip(Icons.event_available_outlined,
                    'Entrega ${o.deliveryDate}'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(o.deliveryAddress,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InvoicePage(order: o),
                ),
              ),
              icon: const Icon(Icons.receipt_outlined, size: 16),
              label: const Text('Ver nota de compra'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            if (o.status == OrderStatus.cancelado &&
                (o.cancellationReason ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline,
                        size: 16, color: AppColors.danger),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Cancelado: ${o.cancellationReason}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            _actions(o, isDistributor),
          ],
        ),
      ),
    );
  }

  Widget _actions(OrderModel o, bool isDistributor) {
    if (isDistributor && o.status == OrderStatus.pendente) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _cancel(o),
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Cancelar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _ship(o),
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Enviar'),
            ),
          ),
        ],
      );
    }
    if (!isDistributor && o.status == OrderStatus.transito) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _confirmDelivery(o),
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: const Text('Confirmar entrega'),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _statusChip(String status) {
    Color bg;
    Color fg;
    IconData icon;
    String label;
    switch (status) {
      case OrderStatus.transito:
        bg = const Color(0xFFE7F1FF);
        fg = const Color(0xFF1F66E5);
        icon = Icons.local_shipping_outlined;
        label = 'Em trânsito';
        break;
      case OrderStatus.cancelado:
        bg = AppColors.danger.withValues(alpha: 0.12);
        fg = AppColors.danger;
        icon = Icons.cancel_outlined;
        label = 'Cancelado';
        break;
      case OrderStatus.entregue:
        bg = AppColors.success.withValues(alpha: 0.14);
        fg = AppColors.success;
        icon = Icons.check_circle_outline;
        label = 'Entregue';
        break;
      case OrderStatus.pendente:
      default:
        bg = const Color(0xFFFFF4D6);
        fg = const Color(0xFF8A6300);
        icon = Icons.schedule;
        label = 'Pendente';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              )),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              )),
        ],
      ),
    );
  }
}
