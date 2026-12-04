import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:omni_warehouse_mob/shared/widgets/searchable_dropdown_form_field.dart';

void main() {
  testWidgets('filters options and saves the selected value', (tester) async {
    String? selectedRack;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SearchableDropdownFormField<String>(
              key: const ValueKey('rack-selector'),
              initialValue: selectedRack,
              options: const ['RACK-A-01', 'RACK-B-02'],
              labelBuilder: (rack) => rack,
              decoration: const InputDecoration(labelText: 'Rak sumber'),
              onChanged: (rack) => setState(() => selectedRack = rack),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('rack-selector')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rack-b');
    await tester.pumpAndSettle();

    expect(find.text('RACK-A-01'), findsNothing);
    expect(find.text('RACK-B-02'), findsOneWidget);

    await tester.tap(find.text('RACK-B-02'));
    await tester.pumpAndSettle();

    expect(selectedRack, 'RACK-B-02');
    expect(find.text('RACK-B-02'), findsOneWidget);
  });
}
