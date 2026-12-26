import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/theme/app_theme.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();

    return PageBody(
      children: [
        const PageHeading(
          title: 'انبار و موجودی',
          subtitle: 'کنترل ورود و خروج کالا و هشدار موجودی کم',
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            MetricCard(
              title: 'موجودی کل',
              value: '${state.totalStock}',
              icon: Icons.warehouse_outlined,
              color: AppTheme.primary,
            ),
            MetricCard(
              title: 'رو به اتمام',
              value: '${state.lowStock}',
              icon: Icons.warning_amber_rounded,
              color: AppTheme.orange,
            ),
            MetricCard(
              title: 'ناموجود',
              value: '${state.outOfStock}',
              icon: Icons.remove_shopping_cart_outlined,
              color: AppTheme.red,
            ),
          ],
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: 'موجودی کالاها',
          child: Column(
            children: state.products.map((product) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(product.name),
                subtitle: Text(product.sku),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${product.stock} عدد',
                      style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () => _adjust(context, product),
                      icon: const Icon(
                        Icons.tune,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'گردش انبار',
          child: Column(
            children: state.movements.map((movement) {
              final isIncoming = movement.type == 'ورود';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isIncoming ? Icons.south_west : Icons.north_east,
                  color: isIncoming ? AppTheme.green : AppTheme.orange,
                ),
                title: Text(movement.product),
                subtitle: Text('${movement.date} • ${movement.note}'),
                trailing: Text('${movement.type} ${movement.quantity}'),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

Future<void> _adjust(BuildContext context, ShopProduct product) async {
  final quantityController = TextEditingController();
  String movementType = 'ورود';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: Container(
        margin: const EdgeInsets.only(top: 52),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: const BoxDecoration(
          color: Color(0xFFFDFEFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(4)))),
            const SizedBox(height: 16),
            Text('اصلاح موجودی • ${product.name}', style: const TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: movementType,
              decoration: const InputDecoration(labelText: 'نوع گردش'),
              items: const ['ورود', 'خروج']
                  .map((item) => DropdownMenuItem<String>(value: item, child: Text(item)))
                  .toList(),
              onChanged: (value) => movementType = value ?? movementType,
            ),
            const SizedBox(height: 9),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'تعداد'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('انصراف'))),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final quantity = int.tryParse(quantityController.text) ?? 0;
                      if (quantity > 0) {
                        context.read<ShopState>().adjustStock(
                          product,
                          movementType == 'ورود' ? quantity : -quantity,
                          'اصلاح دستی انبار',
                        );
                      }
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('ثبت گردش'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  quantityController.dispose();
}
