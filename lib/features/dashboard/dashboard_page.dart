import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/shop_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/orders_page.dart';
import '../../shared/widgets.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _range = 'هفته';

  static const _ranges = ['امروز', 'هفته', 'ماه', 'همه'];

  List<FlSpot> get _spots {
    switch (_range) {
      case 'امروز':
        return const [
          FlSpot(0, 1.2), FlSpot(1, 2.4), FlSpot(2, 1.8),
          FlSpot(3, 3.6), FlSpot(4, 3.1), FlSpot(5, 4.8),
          FlSpot(6, 5.4),
        ];
      case 'ماه':
        return const [
          FlSpot(0, 3.2), FlSpot(1, 4.1), FlSpot(2, 3.7),
          FlSpot(3, 5.3), FlSpot(4, 5.0), FlSpot(5, 6.4),
        ];
      case 'همه':
        return const [
          FlSpot(0, 2.1), FlSpot(1, 2.8), FlSpot(2, 3.6),
          FlSpot(3, 3.2), FlSpot(4, 4.4), FlSpot(5, 5.1),
          FlSpot(6, 4.8), FlSpot(7, 6.0), FlSpot(8, 6.7),
          FlSpot(9, 6.2), FlSpot(10, 7.3), FlSpot(11, 7.8),
        ];
      default:
        return const [
          FlSpot(0, 2), FlSpot(1, 3.8), FlSpot(2, 3.1),
          FlSpot(3, 5.4), FlSpot(4, 4.7), FlSpot(5, 6.8),
          FlSpot(6, 6.1),
        ];
    }
  }

  String _bottomLabel(double value) {
    final index = value.toInt();
    switch (_range) {
      case 'امروز':
        const labels = ['۸', '۱۰', '۱۲', '۱۴', '۱۶', '۱۸', '۲۰'];
        return index >= 0 && index < labels.length ? labels[index] : '';
      case 'ماه':
        const labels = ['۱', '۶', '۱۱', '۱۶', '۲۱', '۲۶'];
        return index >= 0 && index < labels.length ? labels[index] : '';
      case 'همه':
        const labels = ['فر', 'ار', 'خر', 'تیر', 'م', 'شه', 'م', 'آب', 'م', 'م', 'ب', 'اس'];
        return index >= 0 && index < labels.length ? labels[index] : '';
      default:
        const labels = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
        return index >= 0 && index < labels.length ? labels[index] : '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxX = (_spots.length - 1).toDouble();

    final metrics = <Widget>[
      MetricCard(
        title: 'فروش امروز',
        value: '۱۲,۸۵۰,۰۰۰',
        icon: Icons.account_balance_wallet_outlined,
        color: AppTheme.green,
        hint: '۱۲٪ افزایش',
      ),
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
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;
            final columns = constraints.maxWidth < 310 ? 1 : 2;
            final cardWidth = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final metric in metrics)
                  SizedBox(width: cardWidth, height: 88, child: metric),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'روند فروش',
          trailing: Text(
            _range == 'امروز'
                ? 'امروز'
                : _range == 'هفته'
                    ? '۷ روز اخیر'
                    : _range == 'ماه'
                        ? '۳۰ روز اخیر'
                        : '۱۲ ماه اخیر',
            style: const TextStyle(
              fontFamily: 'Dana',
              color: AppTheme.muted,
              fontSize: 10,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppTheme.ink.withValues(alpha: .035),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    for (final range in _ranges)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _range = range),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _range == range
                                  ? Colors.white.withValues(alpha: .94)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _range == range
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.ink.withValues(alpha: .06),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              range,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Dana',
                                fontSize: 10,
                                fontWeight: _range == range
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: _range == range
                                    ? AppTheme.primary
                                    : AppTheme.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: screenWidth < 380 ? 160 : 178,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  child: LineChart(
                    key: ValueKey(_range),
                    LineChartData(
                      minX: 0,
                      maxX: maxX,
                      minY: 0,
                      maxY: 9,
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
                            reservedSize: 22,
                            interval: 2,
                            getTitlesWidget: _chartValueLabel,
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 22,
                            interval: _range == 'همه' ? 1 : 1,
                            getTitlesWidget: (value, meta) => Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                _bottomLabel(value),
                                style: const TextStyle(
                                  fontFamily: 'Dana',
                                  color: AppTheme.muted,
                                  fontSize: 9,
                                ),
                              ),
                            ),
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
                          spots: _spots,
                        ),
                      ],
                    ),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                  ),
                ),
              ),
            ],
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

Widget _chartValueLabel(double value, TitleMeta meta) => Padding(
      padding: const EdgeInsets.only(right: 3),
      child: Text(
        persianDigits(value.toInt()),
        style: const TextStyle(
          fontFamily: 'Dana',
          color: AppTheme.muted,
          fontSize: 9,
        ),
      ),
    );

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
}
