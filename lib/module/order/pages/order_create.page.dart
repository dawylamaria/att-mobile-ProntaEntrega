import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';
import 'package:prontaentrega/module/order/order.controller.dart';
import 'package:prontaentrega/module/order/order.model.dart';
import 'package:prontaentrega/module/order/pages/invoice.page.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class OrderCreatePage extends StatefulWidget {
  final ProductModel product;
  final HeadquartersModel headquarters;
  final DistributorModel? distributor;
  const OrderCreatePage({
    super.key,
    required this.product,
    required this.headquarters,
    this.distributor,
  });

  @override
  State<OrderCreatePage> createState() => _OrderCreatePageState();
}

class _OrderCreatePageState extends State<OrderCreatePage> {
  late final TextEditingController _qty;
  late final TextEditingController _address;
  String _payment = PaymentMethod.pix;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _qty = TextEditingController(
      text: widget.product.minimumPurchase.toString(),
    );
    _address = TextEditingController();
    _qty.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _qty.dispose();
    _address.dispose();
    super.dispose();
  }

  int get _qtyInt => int.tryParse(_qty.text) ?? 0;
  double get _subtotal => widget.product.value * _qtyInt;
  double get _total => _subtotal + widget.headquarters.deliveryCost;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      final order = await OrderController.create(
        product: widget.product,
        headquarters: widget.headquarters,
        distributor: widget.distributor,
        quantity: _qtyInt,
        deliveryAddress: _address.text,
        paymentMethod: _payment,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => InvoicePage(order: order)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final hq = widget.headquarters;
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Finalizar pedido')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(mobile ? 14 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge),
                              const SizedBox(height: 4),
                              Text(
                                '${widget.distributor?.name ?? '-'} · ${hq.name}',
                                style:
                                    Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Mínimo ${p.minimumPurchase}  ·  Estoque ${p.quantity}',
                                style:
                                    Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Dados da entrega',
                            style:
                                Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _qty,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantidade',
                            prefixIcon:
                                Icon(Icons.confirmation_number_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _address,
                          decoration: const InputDecoration(
                            labelText: 'Endereço de entrega',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Forma de pagamento',
                            style:
                                Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        _paymentTile(PaymentMethod.pix, 'PIX',
                            Icons.qr_code_2, 'Aprovação instantânea'),
                        _paymentTile(
                            PaymentMethod.credito,
                            'Cartão de Crédito',
                            Icons.credit_card,
                            'Em até 12x'),
                        _paymentTile(
                            PaymentMethod.debito,
                            'Cartão de Débito',
                            Icons.credit_card_outlined,
                            'Débito à vista'),
                        _paymentTile(PaymentMethod.boleto, 'Boleto',
                            Icons.receipt_outlined, 'Vence em 3 dias úteis'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _summaryRow('Subtotal',
                            'R\$ ${_subtotal.toStringAsFixed(2)}'),
                        const SizedBox(height: 6),
                        _summaryRow('Frete',
                            'R\$ ${hq.deliveryCost.toStringAsFixed(2)}'),
                        const Divider(height: 22),
                        _summaryRow(
                          'Total',
                          'R\$ ${_total.toStringAsFixed(2)}',
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _confirm,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(_loading
                        ? 'Enviando...'
                        : 'Confirmar pedido e gerar nota'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paymentTile(
      String value, String label, IconData icon, String hint) {
    final selected = _payment == value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _payment = value),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.white,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon,
                  color: selected ? AppColors.primary : AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textDark,
                        )),
                    Text(hint,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle,
                    color: AppColors.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: highlight ? 16 : 14,
            color: highlight ? AppColors.navy : AppColors.textMuted,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: highlight ? 18 : 14,
            color: highlight ? AppColors.primary : AppColors.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
