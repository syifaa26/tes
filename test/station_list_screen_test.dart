import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/core/theme/app_theme.dart';
import 'package:q_fuel/features/station/presentation/screens/station_list_screen.dart';
import 'package:q_fuel/core/router/app_router.dart';
import 'station_test_support.dart';

void main() {
  testWidgets('Pencarian mencakup alamat, kondisi kosong, dan reset', (
    tester,
  ) async {
    await tester.pumpWidget(
      StationTestProviders(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const StationListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final search = find.byType(TextFormField);

    await tester.enterText(search, '  BALIKPAPAN UTARA  ');
    await tester.pump();
    expect(find.text('SPBU Kilo 4'), findsOneWidget);
    expect(find.text('SPBU Pertamina MT Haryono'), findsNothing);

    await tester.enterText(search, 'tidak-ada-di-katalog');
    await tester.pump();
    expect(find.text('SPBU Tidak Ditemukan'), findsOneWidget);

    await tester.enterText(search, '');
    await tester.pump();
    expect(find.text('SPBU Kilo 4'), findsOneWidget);
    expect(find.text('SPBU Tidak Ditemukan'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Informasi prototipe dan akses lisensi dapat dibuka', (
    tester,
  ) async {
    final router = AppRouter.createRouter();
    await tester.pumpWidget(
      StationTestProviders(
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tentang aplikasi dan lisensi'));
    await tester.pumpAndSettle();
    expect(find.text('Q-Fuel'), findsOneWidget);
    expect(find.text('Versi pengembangan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Lihat lisensi'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Lihat lisensi'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
    router.dispose();
  });
}
