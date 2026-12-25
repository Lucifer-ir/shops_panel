enum OrderStatus { pending, processing, shipped, delivered, cancelled }

class ShopProduct {
  ShopProduct({required this.id, required this.name, required this.sku, required this.price, required this.stock, required this.category, this.active = true});
  final String id, name, sku, category;
  final int price, stock;
  final bool active;
  ShopProduct copyWith({String? name, String? sku, int? price, int? stock, String? category, bool? active}) => ShopProduct(id:id,name:name??this.name,sku:sku??this.sku,price:price??this.price,stock:stock??this.stock,category:category??this.category,active:active??this.active);
}

class ShopOrder {
  ShopOrder({required this.id, required this.customer, required this.date, required this.total, required this.items, required this.status, required this.shipping});
  final String id, customer, date, shipping;
  final int total, items;
  final OrderStatus status;
  ShopOrder copyWith({OrderStatus? status}) => ShopOrder(id:id,customer:customer,date:date,total:total,items:items,status:status??this.status,shipping:shipping);
}

class ShippingMethod {
  ShippingMethod({required this.name, required this.description, required this.cost, required this.days, this.enabled = true});
  final String name, description;
  final int cost, days;
  final bool enabled;
  ShippingMethod copyWith({String? name, String? description, int? cost, int? days, bool? enabled}) => ShippingMethod(name:name??this.name,description:description??this.description,cost:cost??this.cost,days:days??this.days,enabled:enabled??this.enabled);
}

class InventoryMovement {
  const InventoryMovement({required this.product, required this.type, required this.quantity, required this.date, required this.note});
  final String product, type, date, note;
  final int quantity;
}
