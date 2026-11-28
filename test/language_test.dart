import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lab_instrument_identifier/main.dart';
import 'package:lab_instrument_identifier/l10n/app_localizations.dart';
import 'package:lab_instrument_identifier/providers/language_provider.dart';
import 'package:lab_instrument_identifier/providers/catalog_provider.dart';
import 'package:lab_instrument_identifier/providers/providers.dart';
import 'package:lab_instrument_identifier/services/catalog_service.dart';
import 'package:lab_instrument_identifier/models/prediction.dart';

class MemoryLanguage implements LanguageStore {
  String value = 'es';
  bool fail = false;
  @override
  Future<String> load() async => value;
  @override
  Future<void> save(String language) async {
    if (fail) throw StateError('disk');
    value = language;
  }
}

class ResultExample extends PredictionNotifier {
  ResultExample(super.ref) {
    state = const PredictionState.success([
      Prediction(name: 'Embudos', confidence: .91, category: 'Transferencia')
    ]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await rootBundle.loadString('assets/l10n/en.json');
  });
  final messages = (jsonDecode(File('assets/l10n/en.json').readAsStringSync())
          as Map<String, dynamic>)
      .cast<String, String>();
  final english = AppLocalizations('en', messages);
  final items = CatalogService.decode(
      File('assets/catalog/instruments.json').readAsStringSync());
  test('traduce las veinte fichas conservando datos fuente', () {
    for (final item in items) {
      for (final text in [
        item.name,
        item.description,
        item.principle,
        ...item.parts,
        ...item.steps,
        ...item.applications,
        ...item.safety
      ]) {
        expect(messages.containsKey(text), isTrue, reason: 'Falta: $text');
        expect(english.translate(text), isNotEmpty);
        expect(AppLocalizations('es').translate(text), text);
      }
    }
    expect(english.translate('Hace 1 minutos'), '1 minute ago');
    expect(english.translate('Hace 12 minutos'), '12 minutes ago');
    expect(english.translate('Ficha técnica: Embudos'), 'Fact sheet: Funnel');
    expect(english.translate('https://example.com'), 'https://example.com');
  });
  test('idioma persiste y una preferencia inválida vuelve al español',
      () async {
    final dir = await Directory.systemTemp.createTemp('labster-language-');
    addTearDown(() => dir.delete(recursive: true));
    final store = LanguagePreferencesService(directory: () async => dir);
    expect(await store.load(), 'es');
    await store.save('en');
    expect(await LanguagePreferencesService(directory: () async => dir).load(),
        'en');
    await File('${dir.path}/labster_language.txt').writeAsString('invalid');
    expect(await store.load(), 'es');
  });
  test('fallo de escritura conserva el idioma anterior', () async {
    final store = MemoryLanguage()..fail = true;
    final controller = LanguageController(store, 'es');
    addTearDown(controller.dispose);
    await expectLater(controller.select('en'), throwsStateError);
    expect(controller.state, 'es');
  });
  testWidgets('cambia idioma sin perder ruta y permite volver', (tester) async {
    final store = MemoryLanguage();
    final pending = Completer<void>();
    final container = ProviderContainer(overrides: [
      languageStoreProvider.overrideWithValue(store),
      initializationProvider.overrideWith((ref) => pending.future)
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const MyApp()));
    await tester.pump();
    final router = tester
        .widget<MaterialApp>(find.byType(MaterialApp))
        .routerConfig! as GoRouter;
    router.go('/settings');
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Idioma'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(store.value, 'en');
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(
        identical(
            tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig,
            router),
        isTrue);
    await tester.tap(find.text('Language'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-es')));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(store.value, 'es');
    expect(find.text('Ajustes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final route in [
    '/catalog',
    '/catalog/embudos',
    '/results',
    '/settings'
  ]) {
    testWidgets('pantalla $route en inglés en móvil estrecho', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pending = Completer<void>();
      final container = ProviderContainer(overrides: [
        initialLanguageProvider.overrideWithValue('en'),
        initializationProvider.overrideWith((ref) => pending.future),
        catalogProvider.overrideWith((ref) async => items),
        predictionNotifierProvider.overrideWith((ref) => ResultExample(ref))
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const MyApp()));
      await tester.pump();
      final router = tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .routerConfig! as GoRouter;
      router.go(route, extra: route == '/results' ? 'missing.jpg' : null);
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      final title = switch (route) {
        '/catalog' => 'Educational catalog',
        '/catalog/embudos' => 'Instrument fact sheet',
        '/results' => 'Result',
        _ => 'Settings'
      };
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (route == '/catalog') {
        await tester.enterText(find.byType(TextField), 'funnel');
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        expect(find.text('Funnel'), findsOneWidget);
      }
    });
  }
}
