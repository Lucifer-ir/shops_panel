import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class ShippingPage extends StatelessWidget {
  const ShippingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    return PageBody(
      children: [
        PageHeading(
          title: 'روش‌های ارسال',
          subtitle: 'مدیریت روش‌ها، هزینه و زمان تقریبی تحویل',
          action: FilledButton.icon(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('روش جدید'),
          ),
        ),
        SectionCard(
          title: 'روش‌های فعال و غیرفعال',
          child: Column(
            children: List.generate(state.shipping.length, (index) {
              final method = state.shipping[index];
              return SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: method.enabled,
                onChanged: (value) => state.toggleShipping(index, value),
                title: Text(method.name, style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.bold)),
                subtitle: Text('${method.description}\n${moneyLabel(method.cost)} • ${persianDigits(method.days)} روز کاری'),
                secondary: const Icon(Icons.local_shipping_outlined, color: AppTheme.primary),
              );
            }),
          ),
        ),
      ],
    );
  }
}

Future<void> _add(BuildContext context) async {
  final name = TextEditingController();
  final description = TextEditingController();
  final cost = TextEditingController();
  final days = TextEditingController(text: '2');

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
              const Text('افزودن روش ارسال', style: TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink)),
              const SizedBox(height: 14),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'نام روش')),
              const SizedBox(height: 9),
              TextField(controller: description, decoration: const InputDecoration(labelText: 'توضیحات')),
              const SizedBox(height: 9),
              TextField(controller: cost, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'هزینه (تومان)')),
              const SizedBox(height: 9),
              TextField(controller: days, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'زمان (روز کاری)')),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('انصراف'))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (name.text.trim().isNotEmpty) {
                          context.read<ShopState>().addShipping(ShippingMethod(
                            name: name.text.trim(),
                            description: description.text.trim(),
                            cost: int.tryParse(cost.text) ?? 0,
                            days: int.tryParse(days.text) ?? 1,
                          ));
                        }
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('ذخیره روش'),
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
  description.dispose();
  cost.dispose();
  days.dispose();
}
