String money(int value) => value.toString().replaceAllMapped(RegExp(r'(?<=\\d)(?=(\\d{3})+$)'), (_) => ',');
String moneyLabel(int value) => '${money(value)} تومان';
