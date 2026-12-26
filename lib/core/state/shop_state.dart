import 'package:flutter/foundation.dart';
import '../models/shop_models.dart';

class ShopState extends ChangeNotifier {
  final List<ShopProduct> _products = [
    ShopProduct(id:'P-1001',name:'هدفون بی‌سیم مدل Air Pro',sku:'AIR-120',price:2450000,stock:18,category:'دیجیتال'),
    ShopProduct(id:'P-1002',name:'ساعت هوشمند اسپرت',sku:'WCH-220',price:3890000,stock:7,category:'دیجیتال'),
    ShopProduct(id:'P-1003',name:'کوله‌پشتی روزمره',sku:'BAG-310',price:1250000,stock:0,category:'مد و پوشاک'),
    ShopProduct(id:'P-1004',name:'چراغ مطالعه LED',sku:'HOM-440',price:780000,stock:32,category:'خانه'),
    ShopProduct(id:'P-1005',name:'قمقمه استیل',sku:'SPT-510',price:520000,stock:4,category:'ورزش'),
  ];
  final List<ShopOrder> _orders = [
    ShopOrder(id:'SH-2058',customer:'نگار محمدی',date:'۱۴۰۵/۱۰/۰۵',total:4250000,items:2,status:OrderStatus.pending,shipping:'پست پیشتاز'),
    ShopOrder(id:'SH-2057',customer:'علی رضایی',date:'۱۴۰۵/۱۰/۰۵',total:2450000,items:1,status:OrderStatus.processing,shipping:'تیپاکس'),
    ShopOrder(id:'SH-2056',customer:'سارا کریمی',date:'۱۴۰۵/۱۰/۰۴',total:1770000,items:3,status:OrderStatus.shipped,shipping:'پست پیشتاز'),
    ShopOrder(id:'SH-2055',customer:'مهدی احمدی',date:'۱۴۰۵/۱۰/۰۳',total:3890000,items:1,status:OrderStatus.delivered,shipping:'پیک فروشگاه'),
    ShopOrder(id:'SH-2054',customer:'نازنین موسوی',date:'۱۴۰۵/۱۰/۰۲',total:780000,items:1,status:OrderStatus.cancelled,shipping:'پست سفارشی'),
  ];
  final List<ShippingMethod> _shipping = [
    ShippingMethod(name:'پست پیشتاز',description:'ارسال سراسری با کد رهگیری',cost:85000,days:2),
    ShippingMethod(name:'تیپاکس',description:'ارسال سریع بین‌شهری',cost:125000,days:1),
    ShippingMethod(name:'پیک فروشگاه',description:'تحویل در محدوده شهر',cost:55000,days:1),
  ];
  final List<InventoryMovement> _movements = [
    InventoryMovement(product:'هدفون بی‌سیم مدل Air Pro',type:'ورود',quantity:10,date:'۱۴۰۵/۱۰/۰۵',note:'خرید از تأمین‌کننده'),
    InventoryMovement(product:'ساعت هوشمند اسپرت',type:'خروج',quantity:2,date:'۱۴۰۵/۱۰/۰۴',note:'ثبت سفارش SH-2057'),
  ];
  List<ShopProduct> get products => List.unmodifiable(_products);
  List<ShopOrder> get orders => List.unmodifiable(_orders);
  List<ShippingMethod> get shipping => List.unmodifiable(_shipping);
  List<InventoryMovement> get movements => List.unmodifiable(_movements);
  int get pendingOrders => _orders.where((o)=>o.status==OrderStatus.pending).length;
  int get lowStock => _products.where((p)=>p.stock>0 && p.stock<=5).length;
  int get outOfStock => _products.where((p)=>p.stock==0).length;
  int get productCount => _products.length;
  int get totalStock => _products.fold(0,(s,p)=>s+p.stock);

  void addProduct({required String name, required String sku, required int price, required int stock, required String category}) {
    _products.insert(0,ShopProduct(id:'P-${DateTime.now().millisecondsSinceEpoch}',name:name,sku:sku,price:price,stock:stock,category:category));
    notifyListeners();
  }
  void updateProduct(ShopProduct product) { final i=_products.indexWhere((p)=>p.id==product.id); if(i>=0){_products[i]=product;notifyListeners();} }
  void deleteProduct(String id) { _products.removeWhere((p)=>p.id==id); notifyListeners(); }
  void adjustStock(ShopProduct product,int delta,String note) {
    final i=_products.indexWhere((p)=>p.id==product.id); if(i<0 || product.stock+delta<0)return;
    _products[i]=product.copyWith(stock:product.stock+delta);
    _movements.insert(0,InventoryMovement(product:product.name,type:delta>=0?'ورود':'خروج',quantity:delta.abs(),date:'امروز',note:note)); notifyListeners();
  }
  void updateOrderStatus(String id,OrderStatus status) { final i=_orders.indexWhere((o)=>o.id==id); if(i>=0){_orders[i]=_orders[i].copyWith(status:status);notifyListeners();} }
  void addShipping(ShippingMethod method) { _shipping.add(method); notifyListeners(); }
  void updateShipping(int index, ShippingMethod method) { if (index >= 0 && index < _shipping.length) { _shipping[index] = method; notifyListeners(); } }
  void deleteShipping(int index) { if (index >= 0 && index < _shipping.length) { _shipping.removeAt(index); notifyListeners(); } }
  void toggleShipping(int index,bool value) { _shipping[index]=_shipping[index].copyWith(enabled:value);notifyListeners(); }
}
