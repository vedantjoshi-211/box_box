import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:box_box/core/theme/app_theme.dart';
import 'package:box_box/widgets/common/stitch_primitives.dart';

void main() {
  testWidgets('BOX BOX Stitch theme & primitives smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: Column(
              children: [
                StartingLightsRow(litCount: 3),
                StitchBadge(label: 'NEXT GP', borderColor: AppColors.f1Red),
                CircuitVectorMark(seed: 'Sakhir Bahrain'),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('NEXT GP'), findsOneWidget);
    expect(find.byType(CircuitVectorMark), findsOneWidget);
  });
}
