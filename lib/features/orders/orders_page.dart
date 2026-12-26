import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../shared/widgets.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class OrdersPage extends StatefulWidget{const OrdersPage({super.key});@override State<OrdersPage> createState()=>_OrdersPageState();}
class _OrdersPageState extends State<OrdersPage>{String filter='همه';@override Widget build(BuildContext context){final s=context.watch<ShopState>();final orders=s.orders.where((o)=>filter=='همه'||_statusLabel(o.status)==filter).toList();return PageBody(children:[const PageHeading(title:'مدیریت سفارش‌ها',subtitle:'بررسی سفارش‌های جدید و پیگیری آماده‌سازی و ارسال'),Wrap(spacing:8,children:['همه','در انتظار تأیید','در حال پردازش','ارسال شده','تحویل شده','لغو شده'].map((f)=>ChoiceChip(label:Text(f),selected:filter==f,onSelected:(_)=>setState(()=>filter=f))).toList()),const SizedBox(height:16),SectionCard(title:'${orders.length} سفارش',child:Column(children:orders.map((o)=>ListTile(contentPadding:const EdgeInsets.symmetric(vertical:7),leading:const CircleAvatar(backgroundColor:AppTheme.canvas,child:Icon(Icons.receipt_long_outlined,color:AppTheme.primary)),title:Text(o.id,style:const TextStyle(fontFamily: 'Dana', fontWeight:FontWeight.bold)),subtitle:Text('${o.customer} • ${o.items} قلم • ${o.shipping}\\n${o.date}'),isThreeLine:true,trailing:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.end,children:[Text(moneyLabel(o.total),style:const TextStyle(fontFamily: 'Dana', fontWeight:FontWeight.bold,fontSize:12)),const SizedBox(height:5),StatusPill(label:_statusLabel(o.status),color:_statusColor(o.status))]),onTap:()=>_orderDetails(context,o))).toList()))]);}}
String _statusLabel(OrderStatus s)=>switch(s){OrderStatus.pending=>'در انتظار تأیید',OrderStatus.processing=>'در حال پردازش',OrderStatus.shipped=>'ارسال شده',OrderStatus.delivered=>'تحویل شده',OrderStatus.cancelled=>'لغو شده'};
Color _statusColor(OrderStatus s)=>switch(s){OrderStatus.pending=>AppTheme.orange,OrderStatus.processing=>AppTheme.primary,OrderStatus.shipped=>const Color(0xFF8A6BE8),OrderStatus.delivered=>AppTheme.green,OrderStatus.cancelled=>AppTheme.red};
Future<void> _orderDetails(BuildContext context, ShopOrder order) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        margin: const EdgeInsets.only(top: 80),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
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
            Text('سفارش ${order.id}', style: const TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text('خریدار: ${order.customer}'),
            Text('مبلغ: ${moneyLabel(order.total)}'),
            Text('روش ارسال: ${order.shipping}'),
            const SizedBox(height: 14),
            PopupMenuButton<OrderStatus>(
              position: PopupMenuPosition.under,
              onSelected: (value) {
                context.read<ShopState>().updateOrderStatus(order.id, value);
                Navigator.pop(sheetContext);
              },
              itemBuilder: (_) => OrderStatus.values
                  .map((status) => PopupMenuItem(value: status, child: Text(_statusLabel(status))))
                  .toList(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.swap_vert_rounded, size: 18, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Text('تغییر وضعیت سفارش', style: TextStyle(fontFamily: 'Dana', color: AppTheme.primary, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('بستن')),
          ],
        ),
      ),
    );
