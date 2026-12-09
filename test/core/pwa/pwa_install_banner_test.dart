import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumah_quran_salima/core/pwa/pwa_install_banner.dart';
import 'package:rumah_quran_salima/core/theme/app_theme.dart';

void main() {
  testWidgets('menampilkan aksi pasang dan nanti di layar sempit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var installed = false;
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: PwaInstallBanner(
              onInstall: () => installed = true,
              onDismiss: () => dismissed = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pasang Salima di perangkat'), findsOneWidget);

    await tester.tap(find.text('Pasang aplikasi'));
    expect(installed, isTrue);

    await tester.tap(find.byTooltip('Tutup saran pasang'));
    expect(dismissed, isTrue);
  });
}
