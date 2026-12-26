import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:shops_panel/app.dart';
import 'package:shops_panel/core/state/shop_state.dart';

void main() {
  testWidgets('shop panel app starts', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ShopState(),
        child: const ShopsPanelApp(),
      ),
    );

    expect(find.byType(ShopsPanelApp), findsOneWidget);
  });
}
