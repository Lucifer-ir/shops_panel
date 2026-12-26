import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../customers/customers_page.dart';
import '../dashboard/dashboard_page.dart';
import '../finance/finance_page.dart';
import '../inventory/inventory_page.dart';
import '../marketing/marketing_page.dart';
import '../orders/orders_page.dart';
import '../products/products_page.dart';
import '../settings/settings_page.dart';
import '../shipping/shipping_page.dart';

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
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          top: true,
          bottom: false,
          child: Row(
            children: [
              if (wide)
                Container(
                  width: 240,
                  color: Colors.white,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      const _Brand(),
                      const SizedBox(height: 20),
                      Expanded(
                        child: ListView.builder(
                          itemCount: labels.length,
                          itemBuilder: (context, i) => _nav(i),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'نسخه فروشنده • ${AppConfig.fullVersion}',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 10,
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
                      child: ColoredBox(
                        color: AppTheme.canvas,
                        child: IndexedStack(
                          index: selected,
                          children: pages,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .72),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .92),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.ink.withValues(alpha: .08),
                            blurRadius: 22,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: NavigationBar(
                        height: 68,
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        indicatorColor: AppTheme.primary.withValues(alpha: .12),
                        selectedIndex: selected < 5 ? selected : 0,
                        onDestinationSelected: (index) =>
                            setState(() => selected = index),
                        destinations: List.generate(
                          5,
                          (index) => NavigationDestination(
                            icon: Icon(icons[index], size: 21),
                            selectedIcon: Icon(
                              icons[index],
                              size: 21,
                              color: AppTheme.primary,
                            ),
                            label: labels[index],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _nav(int index) {
    final active = selected == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(vertical: -2),
        selected: active,
        selectedTileColor: AppTheme.primary.withValues(alpha: .08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        leading: Icon(
          icons[index],
          size: 20,
          color: active ? AppTheme.primary : AppTheme.muted,
        ),
        title: Text(
          labels[index],
          style: TextStyle(
            fontSize: 13,
            color: active ? AppTheme.primary : AppTheme.ink,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: () => setState(() => selected = index),
      ),
    );
  }

  Widget _topbar() => Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: AppTheme.border)),
        ),
        child: Row(
          children: [
            if (MediaQuery.sizeOf(context).width < 1000) const _Brand(),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded, size: 21),
            ),
            const SizedBox(width: 6),
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFEAF4FC),
              child: Icon(
                Icons.storefront_outlined,
                color: AppTheme.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 8),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فروشگاه من',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'مدیر فروشگاه',
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
      );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 24),
          SizedBox(width: 7),
          Text(
            'پنل فروشگاه',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppTheme.ink,
            ),
          ),
        ],
      );
}
