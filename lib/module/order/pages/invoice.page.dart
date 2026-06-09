import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/order/order.model.dart';

class InvoicePage extends StatelessWidget {
  final OrderModel order;
  const InvoicePage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nota de compra'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(mobile ? 14 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.success
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.task_alt,
                                  color: AppColors.success),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text('Pedido realizado',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge),
                                  Text('Nº ${order.id ?? '-'}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _section('Vendedor'),
                        _line('Razão social', order.distributorName),
                        _line('CNPJ', order.sellerCnpj ?? '-'),
                        const SizedBox(height: 12),
                        _section('Comprador'),
                        _line('Razão social', order.custumerName),
                        _line('CNPJ', order.buyerCnpj ?? '-'),
                        _line('Endereço de entrega', order.deliveryAddress),
                        const SizedBox(height: 12),
                        _section('Produto'),
                        _line('Descrição', order.productName ?? '-'),
                        _line('Quantidade', '${order.productQuantity}'),
                        const SizedBox(height: 12),
                        _section('Valores'),
                        _line(
                          'Subtotal',
                          'R\$ ${(order.totalValue - order.deliveryCost).toStringAsFixed(2)}',
                        ),
                        _line('Frete',
                            'R\$ ${order.deliveryCost.toStringAsFixed(2)}'),
                        const Divider(height: 22),
                        _line(
                          'Total',
                          'R\$ ${order.totalValue.toStringAsFixed(2)}',
                          highlight: true,
                        ),
                        const SizedBox(height: 12),
                        _section('Entrega'),
                        _line('Previsão', order.deliveryDate),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _payment(context),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Concluir'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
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

  Widget _section(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.textMuted,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: highlight ? 16 : 13,
                color: highlight ? AppColors.primary : AppColors.textDark,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _payment(BuildContext context) {
    final method = order.paymentMethod;
    final amount = 'R\$ ${order.totalValue.toStringAsFixed(2)}';
    Widget content;

    switch (method) {
      case PaymentMethod.pix:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_2, size: 96, color: AppColors.navy),
            const SizedBox(height: 8),
            Text('Escaneie o QR Code para pagar $amount via PIX',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            const SelectableText(
              '00020126360014BR.GOV.BCB.PIX0114+5511999990001520400005303986540${'5'}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
        break;
      case PaymentMethod.credito:
        content = Row(
          children: [
            const Icon(Icons.credit_card,
                size: 36, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cartão de Crédito',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('$amount em até 12x sem juros',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  const Text('Cartão ●●●● ●●●● ●●●● 4242',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: AppColors.textDark,
                      )),
                ],
              ),
            ),
          ],
        );
        break;
      case PaymentMethod.debito:
        content = Row(
          children: [
            const Icon(Icons.credit_card_outlined,
                size: 36, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cartão de Débito',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('$amount debitado à vista',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  const Text('Cartão ●●●● ●●●● ●●●● 8821',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: AppColors.textDark,
                      )),
                ],
              ),
            ),
          ],
        );
        break;
      case PaymentMethod.boleto:
      default:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_outlined,
                    size: 32, color: AppColors.navy),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Boleto bancário · $amount',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const SelectableText(
              '34191.09008 61713.620018 00146.701015 7 99990000010000',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text('Vencimento em 3 dias úteis',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section('Pagamento — ${PaymentMethod.label(method)}'),
        const SizedBox(height: 10),
        content,
      ],
    );
  }
}
