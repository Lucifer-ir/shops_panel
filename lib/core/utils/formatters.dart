String persianDigits(Object? value) {
  return value
      .toString()
      .replaceAll('0', '۰')
      .replaceAll('1', '۱')
      .replaceAll('2', '۲')
      .replaceAll('3', '۳')
      .replaceAll('4', '۴')
      .replaceAll('5', '۵')
      .replaceAll('6', '۶')
      .replaceAll('7', '۷')
      .replaceAll('8', '۸')
      .replaceAll('9', '۹');
}

String money(int value) => value
    .toString()
    .replaceAllMapped(
      RegExp(r'(?<=\\d)(?=(\\d{3})+$)'),
      (_) => ',',
    );

String moneyLabel(int value) => '${persianDigits(money(value))} تومان';
