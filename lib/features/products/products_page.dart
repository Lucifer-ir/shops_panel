import 'dart:ui';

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
  final _search = TextEditingController();
  String _query = '';
  String _category = 'همه';
  String _stockFilter = 'همه';

  static const _categories = ['همه', 'دیجیتال', 'مد و پوشاک', 'خانه', 'ورزش', 'زیبایی', 'سایر'];
  static const _stockFilters = ['همه', 'موجود', 'کم‌موجود', 'ناموجود'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final products = state.products.where((product) {
      final matchesQuery = _query.isEmpty ||
          product.name.toLowerCase().contains(_query.toLowerCase()) ||
          product.sku.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory = _category == 'همه' || product.category == _category;
      final matchesStock = switch (_stockFilter) {
        'موجود' => product.stock > 5,
        'کم‌موجود' => product.stock > 0 && product.stock <= 5,
        'ناموجود' => product.stock == 0,
        _ => true,
      };
      return matchesQuery && matchesCategory && matchesStock;
    }).toList();

    return PageBody(
      children: [
        PageHeading(
          title: 'محصولات',
          subtitle: 'مدیریت و پایش کاتالوگ بیموکالا',
          action: FilledButton.icon(
            onPressed: () => _openProductForm(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('محصول جدید'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              textStyle: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Expanded(child: _summaryTile('کل کالاها', state.productCount, Icons.inventory_2_outlined, AppTheme.primary)),
            const SizedBox(width: 8),
            Expanded(child: _summaryTile('موجودی کل', state.totalStock, Icons.warehouse_outlined, AppTheme.green)),
            const SizedBox(width: 8),
            Expanded(child: _summaryTile('نیازمند تأمین', state.lowStock + state.outOfStock, Icons.warning_amber_rounded, AppTheme.orange)),
          ],
        ),
        const SizedBox(height: 12),
        _GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value.trim()),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'جستجوی نام، کد یا شناسه محصول',
              hintStyle: const TextStyle(fontFamily: 'Dana', fontSize: 11, color: AppTheme.muted),
              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 21),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'پاک کردن جستجو',
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
            ),
            style: const TextStyle(fontFamily: 'Dana', fontSize: 12, color: AppTheme.ink),
          ),
        ),
        const SizedBox(height: 12),
        _filterHeader('دسته‌بندی'),
        const SizedBox(height: 7),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 7),
            itemBuilder: (context, index) {
              final item = _categories[index];
              return _FilterChip(
                label: item,
                selected: _category == item,
                onTap: () => setState(() => _category = item),
              );
            },
          ),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(child: _filterHeader('وضعیت موجودی')),
            Text(
              '${persianDigits(products.length)} کالا',
              style: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (var i = 0; i < _stockFilters.length; i++) ...[
              if (i > 0) const SizedBox(width: 7),
              _FilterChip(
                label: _stockFilters[i],
                selected: _stockFilter == _stockFilters[i],
                onTap: () => setState(() => _stockFilter = _stockFilters[i]),
                compact: true,
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'فهرست محصولات',
                style: TextStyle(fontFamily: 'Dana', color: AppTheme.ink, fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
            Icon(Icons.tune_rounded, size: 16, color: AppTheme.muted),
            const SizedBox(width: 4),
            Text(
              'نمایش ${persianDigits(products.length)} مورد',
              style: const TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 9),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (products.isEmpty)
          _emptyProducts()
        else
          ...products.map(
            (product) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _ProductCard(
                product: product,
                onEdit: () => _openProductForm(context, product),
                onDelete: () => _confirmDelete(context, product),
                onStock: () => _adjustStock(context, product),
              ),
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _summaryTile(String label, int value, IconData icon, Color color) => _GlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: color),
                const Spacer(),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              persianDigits(value),
              style: const TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink, height: 1),
            ),
          ],
        ),
      );

  Widget _filterHeader(String text) => Text(
        text,
        style: const TextStyle(fontFamily: 'Dana', color: AppTheme.ink, fontSize: 11, fontWeight: FontWeight.w700),
      );

  Widget _emptyProducts() => _GlassPanel(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 34, color: AppTheme.primary.withValues(alpha: .65)),
            const SizedBox(height: 10),
            const Text('محصولی پیدا نشد', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.ink)),
            const SizedBox(height: 4),
            const Text('عبارت جستجو یا فیلترها را تغییر دهید.', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                _search.clear();
                setState(() {
                  _query = '';
                  _category = 'همه';
                  _stockFilter = 'همه';
                });
              },
              child: const Text('پاک کردن فیلترها', style: TextStyle(fontFamily: 'Dana', fontSize: 11)),
            ),
          ],
        ),
      );

  Future<void> _confirmDelete(BuildContext context, ShopProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف محصول', style: TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w800)),
        content: Text('«${product.name}» از فهرست محصولات حذف شود؟', style: const TextStyle(fontFamily: 'Dana', fontSize: 12)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف', style: TextStyle(fontFamily: 'Dana'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف', style: TextStyle(fontFamily: 'Dana')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ShopState>().deleteProduct(product.id);
    }
  }

  Future<void> _adjustStock(BuildContext context, ShopProduct product) async {
    final controller = TextEditingController(text: '1');
    var increase = true;
    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => _GlassSheet(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetHandle(),
              const SizedBox(height: 14),
              Text('اصلاح موجودی', style: _sheetTitle),
              const SizedBox(height: 5),
              Text(product.name, style: const TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 11)),
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('افزایش'), icon: Icon(Icons.add_rounded)),
                  ButtonSegment(value: false, label: Text('کاهش'), icon: Icon(Icons.remove_rounded)),
                ],
                selected: {increase},
                onSelectionChanged: (value) => setSheetState(() => increase = value.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'تعداد', prefixIcon: Icon(Icons.numbers_rounded)),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final amount = int.tryParse(controller.text);
                  if (amount == null || amount <= 0) return;
                  Navigator.pop(sheetContext, increase ? amount : -amount);
                },
                child: const Text('ثبت تغییر موجودی', style: TextStyle(fontFamily: 'Dana')),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
    if (result != null && context.mounted) {
      context.read<ShopState>().adjustStock(product, result, 'اصلاح از صفحه محصولات');
    }
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onStock,
  });

  final ShopProduct product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onStock;

  @override
  Widget build(BuildContext context) {
    final stockColor = product.stock == 0
        ? AppTheme.red
        : product.stock <= 5
            ? AppTheme.orange
            : AppTheme.green;
    final stockLabel = product.stock == 0
        ? 'ناموجود'
        : product.stock <= 5
            ? 'موجودی کم'
            : 'موجود';

    return _GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primary.withValues(alpha: .13),
                  AppTheme.primary.withValues(alpha: .045),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: .9)),
            ),
            child: const Icon(Icons.inventory_2_outlined, color: AppTheme.primary, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  '${product.sku}  •  ${product.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        moneyLabel(product.price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(width: 4, height: 4, decoration: BoxDecoration(color: stockColor, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text(
                      '$stockLabel • ${persianDigits(product.stock)}',
                      style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: stockColor, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 3),
          PopupMenuButton<String>(
            position: PopupMenuPosition.under,
            tooltip: 'عملیات محصول',
            icon: const Icon(Icons.more_vert_rounded, color: AppTheme.muted, size: 20),
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'stock') onStock();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('ویرایش محصول', style: TextStyle(fontFamily: 'Dana', fontSize: 11))),
              PopupMenuItem(value: 'stock', child: Text('اصلاح موجودی', style: TextStyle(fontFamily: 'Dana', fontSize: 11))),
              PopupMenuItem(value: 'delete', child: Text('حذف محصول', style: TextStyle(fontFamily: 'Dana', fontSize: 11))),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.compact = false});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withValues(alpha: .11) : Colors.white.withValues(alpha: .52),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppTheme.primary.withValues(alpha: .22) : Colors.white.withValues(alpha: .9)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 11 : 13, vertical: compact ? 7 : 8),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Dana',
                  fontSize: compact ? 9 : 10,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected ? AppTheme.primary : AppTheme.muted,
                ),
              ),
            ),
          ),
        ),
      );
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, this.padding = const EdgeInsets.all(12)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .64),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: .82),
                  const Color(0xFFEAF4FA).withValues(alpha: .58),
                ],
              ),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: Colors.white.withValues(alpha: .94)),
              boxShadow: [
                BoxShadow(color: AppTheme.ink.withValues(alpha: .035), blurRadius: 18, offset: const Offset(0, 5)),
              ],
            ),
            child: child,
          ),
        ),
      );

}

const _sheetTitle = TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink);

Widget _sheetHandle() => Center(
      child: Container(
        width: 38,
        height: 4,
        decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(4)),
      ),
    );

class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              decoration: BoxDecoration(
                color: const Color(0xF2F9FCFF),
                border: Border.all(color: Colors.white.withValues(alpha: .95)),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: SafeArea(top: false, child: child),
            ),
          ),
        ),
      );
}

Future<void> _openProductForm(BuildContext context, [ShopProduct? product]) async {
  final name = TextEditingController(text: product?.name ?? '');
  final sku = TextEditingController(text: product?.sku ?? '');
  final price = TextEditingController(text: product?.price.toString() ?? '');
  final stock = TextEditingController(text: product?.stock.toString() ?? '');
  String category = product?.category ?? 'دیجیتال';
  bool categoryExpanded = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => _GlassSheet(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetHandle(),
              const SizedBox(height: 14),
              Text(product == null ? 'افزودن محصول جدید' : 'ویرایش محصول', style: _sheetTitle),
              const SizedBox(height: 5),
              const Text('اطلاعات کالا را با دقت وارد کنید.', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
              const SizedBox(height: 14),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'نام محصول', prefixIcon: Icon(Icons.inventory_2_outlined))),
              const SizedBox(height: 9),
              TextField(controller: sku, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'کد کالا / SKU', prefixIcon: Icon(Icons.qr_code_2_rounded))),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(child: TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'قیمت (تومان)'))),
                  const SizedBox(width: 9),
                  Expanded(child: TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'موجودی اولیه'))),
                ],
              ),
              const SizedBox(height: 9),
              // Inline animated category selector: avoids Flutter's full-width
              // modal dropdown route on Android and keeps the form context visible.
              InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () => setSheetState(() => categoryExpanded = !categoryExpanded),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: categoryExpanded
                          ? AppTheme.primary.withValues(alpha: .42)
                          : AppTheme.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.category_outlined, size: 19, color: AppTheme.primary),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('دسته‌بندی محصول', style: TextStyle(
                          fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted,
                        )),
                      ),
                      Text(category, style: const TextStyle(
                        fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      )),
                      const SizedBox(width: 7),
                      AnimatedRotation(
                        turns: categoryExpanded ? .5 : 0,
                        duration: const Duration(milliseconds: 220),
                        child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.muted),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: categoryExpanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: ['دیجیتال', 'مد و پوشاک', 'خانه', 'ورزش', 'زیبایی', 'سایر']
                              .map((item) => _FilterChip(
                                    label: item,
                                    selected: category == item,
                                    onTap: () => setSheetState(() {
                                      category = item;
                                      categoryExpanded = false;
                                    }),
                                  ))
                              .toList(),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('انصراف', style: TextStyle(fontFamily: 'Dana')))),
                  const SizedBox(width: 9),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final parsedPrice = int.tryParse(price.text.replaceAll(',', ''));
                        final parsedStock = int.tryParse(stock.text);
                        if (name.text.trim().isEmpty || sku.text.trim().isEmpty || parsedPrice == null || parsedPrice < 0 || parsedStock == null || parsedStock < 0) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام، کد، قیمت و موجودی معتبر وارد کنید', style: TextStyle(fontFamily: 'Dana'))));
                          return;
                        }
                        final state = context.read<ShopState>();
                        if (product == null) {
                          state.addProduct(name: name.text.trim(), sku: sku.text.trim(), price: parsedPrice, stock: parsedStock, category: category);
                        } else {
                          state.updateProduct(product.copyWith(name: name.text.trim(), sku: sku.text.trim(), price: parsedPrice, stock: parsedStock, category: category));
                        }
                        Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('ذخیره محصول', style: TextStyle(fontFamily: 'Dana')),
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
