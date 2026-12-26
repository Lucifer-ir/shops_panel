import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/utils/formatters.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final list = state.products
        .where((p) => p.name.contains(query) || p.sku.contains(query))
        .toList();

    return PageBody(
      children: [
        PageHeading(
          title: 'مدیریت محصولات',
          subtitle: 'افزودن، ویرایش و کنترل وضعیت کالاهای فروشگاه',
          action: FilledButton.icon(
            onPressed: () => _form(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('افزودن'),
          ),
        ),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'جستجوی نام یا کد محصول',
          ),
          onChanged: (value) => setState(() => query = value),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: 'فهرست محصولات • ${list.length} کالا',
          child: Column(
            children: [for (final product in list) _productRow(context, product)],
          ),
        ),
      ],
    );
  }
}

Widget _productRow(BuildContext context, ShopProduct product) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.canvas,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.inventory_2_outlined, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w700)),
                Text('${product.sku} • ${product.category}', style: const TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 10)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(moneyLabel(product.price), style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w700, fontSize: 11)),
              Text('موجودی: ${persianDigits(product.stock)}', style: const TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 10)),
            ],
          ),
          PopupMenuButton<String>(
            position: PopupMenuPosition.under,
            tooltip: 'عملیات محصول',
            onSelected: (value) {
              final state = context.read<ShopState>();
              if (value == 'delete') state.deleteProduct(product.id);
              if (value == 'edit') _form(context, product);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('ویرایش')),
              PopupMenuItem(value: 'delete', child: Text('حذف')),
            ],
          ),
        ],
      ),
    );

Future<void> _form(BuildContext context, [ShopProduct? product]) async {
  final name = TextEditingController(text: product?.name ?? '');
  final sku = TextEditingController(text: product?.sku ?? '');
  final price = TextEditingController(text: product?.price.toString() ?? '');
  final stock = TextEditingController(text: product?.stock.toString() ?? '');
  String category = product?.category ?? 'دیجیتال';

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(4)))),
              const SizedBox(height: 16),
              Text(product == null ? 'محصول جدید' : 'ویرایش محصول', style: const TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink)),
              const SizedBox(height: 14),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'نام محصول')),
              const SizedBox(height: 9),
              TextField(controller: sku, decoration: const InputDecoration(labelText: 'کد کالا / SKU')),
              const SizedBox(height: 9),
              TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'قیمت (تومان)')),
              const SizedBox(height: 9),
              TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تعداد موجودی')),
              const SizedBox(height: 9),
              StatefulBuilder(
                builder: (context, setSheetState) => DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'دسته‌بندی'),
                  items: ['دیجیتال', 'مد و پوشاک', 'خانه', 'ورزش', 'زیبایی', 'سایر']
                      .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) => setSheetState(() => category = value ?? category),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('انصراف'))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (name.text.trim().isEmpty || sku.text.trim().isEmpty) return;
                        final state = context.read<ShopState>();
                        if (product == null) {
                          state.addProduct(name: name.text.trim(), sku: sku.text.trim(), price: int.tryParse(price.text) ?? 0, stock: int.tryParse(stock.text) ?? 0, category: category);
                        } else {
                          state.updateProduct(product.copyWith(name: name.text.trim(), sku: sku.text.trim(), price: int.tryParse(price.text) ?? product.price, stock: int.tryParse(stock.text) ?? product.stock, category: category));
                        }
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('ذخیره محصول'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  name.dispose();
  sku.dispose();
  price.dispose();
  stock.dispose();
}
