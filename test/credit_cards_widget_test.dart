import 'package:drift/native.dart';
import 'package:finance_app/core/providers/database_provider.dart';
import 'package:finance_app/data/local/database.dart';
import 'package:finance_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show compactViewport, money, openSettingsPage;

void expectFieldSpacing(WidgetTester tester, List<Finder> fields) {
  for (var i = 1; i < fields.length; i++) {
    final previous = tester.getRect(fields[i - 1]);
    final next = tester.getRect(fields[i]);
    expect(next.top - previous.bottom, closeTo(12, 0.01));
  }
}

void main() {
  testWidgets('create a card, register a purchase and pay the statement', (
    tester,
  ) async {
    compactViewport(tester);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(name: 'Carteira', type: 'cash'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await openSettingsPage(tester, 'Contas');
    await tester.tap(find.text('Cartões de crédito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo cartão'));
    await tester.pumpAndSettle();
    final closingDate = find.widgetWithText(TextField, 'Dia de fechamento');
    final dueDate = find.widgetWithText(TextField, 'Dia de vencimento');
    expectFieldSpacing(tester, [
      find.widgetWithText(TextField, 'Nome'),
      find.widgetWithText(TextField, 'Limite em R\$'),
      closingDate,
      dueDate,
    ]);
    await tester.enterText(
      find.widgetWithText(TextField, 'Nome'),
      'Meu cartão',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Limite em R\$'),
      '500',
    );
    addTearDown(tester.view.resetViewInsets);
    tester.view.physicalSize = const Size(360, 660);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.ensureVisible(closingDate);
    await tester.enterText(closingDate, '20');
    await tester.ensureVisible(dueDate);
    expect(dueDate.hitTestable(), findsOneWidget);
    await tester.enterText(dueDate, '10');
    await tester.pumpAndSettle();
    expect(find.text('Salvar').hitTestable(), findsOneWidget);
    tester.view.physicalSize = const Size(393, 852);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu cartão'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova compra'));
    await tester.pumpAndSettle();
    expectFieldSpacing(tester, [
      find.widgetWithText(TextField, 'Descrição'),
      find.widgetWithText(TextField, 'Valor total em R\$'),
      find.widgetWithText(TextField, 'Número de parcelas'),
      find.widgetWithText(DropdownButtonFormField<int>, 'Categoria'),
    ]);
    await tester.enterText(
      find.widgetWithText(TextField, 'Descrição'),
      'Mercado',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Valor total em R\$'),
      '100',
    );
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(money('R\$ 400,00'), findsOneWidget);
    await tester.tap(find.byType(ExpansionTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsOneWidget);
    await tester.tap(find.text('Pagar fatura'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carteira').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar pagamento'));
    await tester.pumpAndSettle();
    expect(
      (await db.select(db.accounts).getSingle()).currentBalanceCents,
      -10000,
    );
    expect(money('R\$ 500,00'), findsNWidgets(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(money('−R\$ 100,00'), findsAtLeastNWidgets(1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
