import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../dashboard/dashboard_page.dart';
import '../products/products_page.dart';
import '../orders/orders_page.dart';
import '../inventory/inventory_page.dart';
import '../shipping/shipping_page.dart';
import '../finance/finance_page.dart';
import '../customers/customers_page.dart';
import '../marketing/marketing_page.dart';
import '../settings/settings_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;

  final pages = const [
    DashboardPage(),
    ProductsPage(),
    OrdersPage(),
    InventoryPage(),
    ShippingPage(),
    FinancePage(),
    CustomersPage(),
    MarketingPage(),
    SettingsPage(),
  ];

  final labels = const [
    'نمای کلی',
    'محصولات',
    'سفارش‌ها',
    'موجودی انبار',
    'روش‌های ارسال',
    'مالی و تسویه',
    'مشتریان',
    'تخفیف‌ها',
    'تنظیمات',
  ];

  final icons = const [
    Icons.space_dashboard_outlined,
    Icons.inventory_2_outlined,
    Icons.shopping_bag_outlined,
    Icons.warehouse_outlined,
    Icons.local_shipping_outlined,
    Icons.account_balance_wallet_outlined,
    Icons.people_alt_outlined,
    Icons.sell_outlined,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppTheme.canvas,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: Scaffold(
        body: Row(
          children: [
            if (wide)
              Container(
                width: 250,
                color: Colors.white,
                child: Column(
                  children: [
                    const SizedBox(height: 28),
                    const _Brand(),
                    const SizedBox(height: 28),
                    Expanded(
                      child: ListView.builder(
                        itemCount: labels.length,
                        itemBuilder: (context, i) => _nav(i),
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'نسخه فروشنده • ${AppConfig.fullVersion}',
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  _topbar(),
                  Expanded(
                    child: IndexedStack(index: selected, children: pages),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: selected < 5 ? selected : 0,
                onDestinationSelected: (i) => setState(() => selected = i),
                destinations: List.generate(
                  5,
                  (i) => NavigationDestination(
                    icon: Icon(icons[i]),
                    label: labels[i],
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _nav(int i) {
    final active = selected == i;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        selected: active,
        selectedTileColor: AppTheme.primary.withValues(alpha: .09),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: Icon(
          icons[i],
          color: active ? AppTheme.primary : AppTheme.muted,
        ),
        title: Text(
          labels[i],
          style: TextStyle(
            color: active ? AppTheme.primary : AppTheme.ink,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: () => setState(() => selected = i),
      ),
    );
  }

  Widget _topbar() => Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: AppTheme.border)),
        ),
        child: Row(
          children: [
            if (MediaQuery.sizeOf(context).width < 1000) const _Brand(),
            const Spacer(),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            const SizedBox(width: 8),
            const CircleAvatar(
              backgroundColor: Color(0xFFEAF4FC),
              child: Icon(Icons.storefront_outlined, color: AppTheme.primary),
            ),
            const SizedBox(width: 10),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فروشگاه من',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'مدیر فروشگاه',
                  style: TextStyle(color: AppTheme.muted, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(width: 12),
          ],
        ),
      );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 28),
          SizedBox(width: 9),
          Text(
            'پنل فروشگاه',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppTheme.ink,
            ),
          ),
        ],
      );
}
