import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_flutter/p8.dart';

void main() {
  testWidgets('tampilan awal 0', (t) async {
    await t.pumpWidget(const MaterialApp(home: SetStateCounter()));
    expect(find.text('0'), findsOneWidget);
  });
  testWidgets('tambah, kurang, tidak negatif', (t) async {
    await t.pumpWidget(const MaterialApp(home: ProviderCounter()));
    await t.tap(find.byIcon(Icons.add));
    await t.pump();
    expect(find.text('1'), findsOneWidget);
    await t.tap(find.byIcon(Icons.remove));
    await t.tap(find.byIcon(Icons.remove));
    await t.pump();
    expect(find.text('0'), findsOneWidget);
  });
}
