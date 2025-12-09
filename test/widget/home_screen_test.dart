import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weathersphere_pro/features/weather/presentation/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen displays loading widget initially', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );
    
    // Verify loading widget is displayed
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

