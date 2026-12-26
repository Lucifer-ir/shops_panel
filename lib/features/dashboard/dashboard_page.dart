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
    final screenWidth = MediaQuery.sizeOf(context).width;

    final metrics = <Widget>[
      MetricCard(
        title: 'سفارش‌های جدید',
        value: persianDigits(state.pendingOrders),
        icon: Icons.shopping_bag_outlined,
        color: AppTheme.primary,
        hint: 'نیازمند بررسی',
      ),
      MetricCard(
        title: 'کل محصولات',
        value: persianDigits(state.productCount),
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFF8A6BE8),
      ),
      MetricCard(
        title: 'موجودی کل',
        value: persianDigits(state.totalStock),
        icon: Icons.warehouse_outlined,
        color: AppTheme.orange,
        hint: 'واحد کالا',
      ),
    ];

    return PageBody(
      children: [
        PageHeading(
          title: 'نمای کلی فروشگاه',
          subtitle: 'خلاصه عملکرد و وضعیت امروز فروشگاه شما',
          action: IconButton(
            tooltip: 'مشاهده فروشگاه',
            onPressed: () {},
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: .62),
              foregroundColor: AppTheme.primary,
              side: BorderSide(color: Colors.white.withValues(alpha: .9)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        SectionCard(
          title: 'فروش امروز',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.green.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '۱۲٪ افزایش',
              style: TextStyle(
                fontFamily: 'Dana',
                color: AppTheme.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppTheme.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '۱۲,۸۵۰,۰۰۰ تومان',
                      style: TextStyle(
                        fontFamily: 'Dana',
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'مجموع فروش ثبت‌شده امروز',
                      style: TextStyle(
                        fontFamily: 'Dana',
                        fontSize: 10,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.trending_up_rounded,
                color: AppTheme.green,
                size: 22,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 390 ? 1 : 2;
            final gap = 10.0;
            final cardWidth = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final metric in metrics)
                  SizedBox(
                    width: cardWidth,
                    height: 116,
                    child: metric,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'روند فروش',
          trailing: const Text(
            '۷ روز اخیر',
            style: TextStyle(
              fontFamily: 'Dana',
              color: AppTheme.muted,
              fontSize: 10,
            ),
          ),
          child: SizedBox(
            height: screenWidth < 380 ? 174 : 190,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 8,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppTheme.ink.withValues(alpha: .075),
                    strokeWidth: 1,
                    dashArray: [4, 5],
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 2,
                      getTitlesWidget: _chartLabel,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 23,
                      interval: 1,
                      getTitlesWidget: _chartLabel,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => spots
                        .map(
                          (spot) => LineTooltipItem(
                            persianDigits(spot.y.toStringAsFixed(1)),
                            const TextStyle(
                              fontFamily: 'Dana',
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    curveSmoothness: .22,
                    barWidth: 2.8,
                    color: AppTheme.primary,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.primary.withValues(alpha: .075),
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
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'وضعیت موجودی',
          child: Column(
            children: [
              _stockRow('موجود', state.totalStock, AppTheme.green),
              const Divider(height: 13, color: AppTheme.border),
              _stockRow('رو به اتمام', state.lowStock, AppTheme.orange),
              const Divider(height: 13, color: AppTheme.border),
              _stockRow('ناموجود', state.outOfStock, AppTheme.red),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'سفارش‌های اخیر',
          trailing: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrdersPage()),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'همه سفارش‌ها',
              style: TextStyle(fontFamily: 'Dana', fontSize: 11),
            ),
          ),
          child: Column(
            children: [
              for (final order in state.orders.take(4))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.id,
                              style: const TextStyle(
                                fontFamily: 'Dana',
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: AppTheme.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${order.customer} • ${order.date}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Dana',
                                fontSize: 10,
                                color: AppTheme.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        moneyLabel(order.total),
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'Dana',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: AppTheme.ink,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _chartLabel(double value, TitleMeta meta) {
  final label = meta.axisSide == AxisSide.bottom
      ? persianDigits(value.toInt() + 1)
      : persianDigits(value.toInt());
  return Padding(
    padding: EdgeInsets.only(
      top: meta.axisSide == AxisSide.bottom ? 5 : 0,
      right: meta.axisSide == AxisSide.left ? 3 : 0,
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Dana',
        color: AppTheme.muted,
        fontSize: 9,
      ),
    ),
  );
}

Widget _stockRow(String label, int count, Color color) => Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Dana',
              fontSize: 11,
              color: AppTheme.ink,
            ),
          ),
        ),
        Text(
          persianDigits(count),
          style: const TextStyle(
            fontFamily: 'Dana',
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: AppTheme.ink,
          ),
        ),
      ],
    );
