import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/shop_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/orders_page.dart';
import '../../shared/widgets.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width < 700 ? (width - 36) / 2 : 220.0;

    return PageBody(
      children: [
        PageHeading(
          title: 'نمای کلی فروشگاه',
          subtitle: 'خلاصه عملکرد و وضعیت امروز فروشگاه شما',
          action: IconButton(
            tooltip: 'مشاهده فروشگاه',
            onPressed: () {},
            icon: const Icon(Icons.open_in_new, size: 19),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: cardWidth,
              height: 112,
              child: const MetricCard(
                title: 'فروش امروز',
                value: '۱۲,۸۵۰,۰۰۰',
                icon: Icons.trending_up_rounded,
                color: AppTheme.green,
                hint: '↑ ۱۲٪',
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 124,
              child: MetricCard(
                title: 'سفارش‌های جدید',
                value: persianDigits(state.pendingOrders),
                icon: Icons.shopping_bag_outlined,
                color: AppTheme.primary,
                hint: 'نیازمند بررسی',
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 124,
              child: MetricCard(
                title: 'کل محصولات',
                value: persianDigits(state.productCount),
                icon: Icons.inventory_2_outlined,
                color: const Color(0xFF8A6BE8),
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 124,
              child: MetricCard(
                title: 'موجودی کل',
                value: persianDigits(state.totalStock),
                icon: Icons.warehouse_outlined,
                color: AppTheme.orange,
                hint: 'واحد کالا',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final chart = SectionCard(
              title: 'روند فروش',
              trailing: const Text(
                '۷ روز اخیر',
                style: TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 10),
              ),
              child: SizedBox(
                height: 172,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 2,
                      getDrawingHorizontalLine: (_) => const FlLine(
                        color: AppTheme.border,
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                    ),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          getTitlesWidget: _chartLabel,
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          getTitlesWidget: _chartLabel,
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        curveSmoothness: .25,
                        barWidth: 2.5,
                        color: AppTheme.primary,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppTheme.primary.withValues(alpha: .07),
                        ),
                        spots: const [
                          FlSpot(0, 2),
                          FlSpot(1, 3.8),
                          FlSpot(2, 3.1),
                          FlSpot(3, 5.4),
                          FlSpot(4, 4.7),
                          FlSpot(5, 6.8),
                          FlSpot(6, 6.1),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );

            final stock = SectionCard(
              title: 'وضعیت موجودی',
              child: Column(
                children: [
                  _stockRow('موجود', state.totalStock, AppTheme.green),
                  const Divider(height: 14, color: AppTheme.border),
                  _stockRow('رو به اتمام', state.lowStock, AppTheme.orange),
                  const Divider(height: 14, color: AppTheme.border),
                  _stockRow('ناموجود', state.outOfStock, AppTheme.red),
                ],
              ),
            );

            if (constraints.maxWidth >= 850) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: chart),
                  const SizedBox(width: 10),
                  Expanded(flex: 2, child: stock),
                ],
              );
            }

            return Column(
              children: [
                chart,
                const SizedBox(height: 10),
                stock,
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: 'سفارش‌های اخیر',
          trailing: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrdersPage()),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('همه سفارش‌ها'),
          ),
          child: Column(
            children: state.orders.take(4).map((order) {
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  order.id,
                  style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${order.customer} • ${order.date}',
                  style: const TextStyle(fontFamily: 'Dana', fontSize: 11),
                ),
                trailing: Text(
                  moneyLabel(order.total),
                  style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w700),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

Widget _chartLabel(double value, TitleMeta meta) {
  final label = value == value.roundToDouble()
      ? persianDigits(value.toInt())
      : persianDigits(value.toStringAsFixed(1));
  return Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      label,
      style: const TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 9),
    ),
  );
}

Widget _stockRow(String label, int count, Color color) => Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(fontFamily: 'Dana', fontSize: 12)),
        ),
        Text(
          persianDigits(count),
          style: const TextStyle(fontFamily: 'Dana', 
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
