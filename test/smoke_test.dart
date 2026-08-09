import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_glass/luma_glass.dart';

void main() {
  testWidgets('surface and static backdrop can be built', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LumaGlassBackdrop(
          mode: LumaGlassBackdropMode.static,
          texture: LumaGlassTexture.snowflakes,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: SizedBox(
                width: 220,
                height: 120,
                child: LumaGlassSurface(
                  clarity: 55,
                  padding: EdgeInsets.all(16),
                  child: Text('LumaGlass'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('LumaGlass'), findsOneWidget);
  });
}
