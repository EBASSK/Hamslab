import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Preferencia independiente de tema e historial. No cambia las etiquetas del
/// modelo ni las claves persistidas de los instrumentos.
abstract class LanguageStore {
  Future<String> load();
  Future<void> save(String language);
}

class LanguagePreferencesService implements LanguageStore {
  final Future<Directory> Function() directory;
  LanguagePreferencesService({Future<Directory> Function()? directory})
      : directory = directory ?? getApplicationSupportDirectory;
  Future<File> _file() async =>
      File(path.join((await directory()).path, 'labster_language.txt'));
  @override
  Future<String> load() async {
    try {
      return (await (await _file()).readAsString()).trim() == 'en'
          ? 'en'
          : 'es';
    } catch (_) {
      return 'es';
    }
  }

  @override
  Future<void> save(String language) async {
    if (!['es', 'en'].contains(language)) throw ArgumentError.value(language);
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(language, flush: true);
  }
}

final languageStoreProvider =
    Provider<LanguageStore>((ref) => LanguagePreferencesService());
final initialLanguageProvider = Provider<String>((ref) => 'es');
final languageProvider = StateNotifierProvider<LanguageController, String>(
    (ref) => LanguageController(
        ref.watch(languageStoreProvider), ref.watch(initialLanguageProvider)));

/// Solo confirma la selección tras persistir; evita escrituras simultáneas.
class LanguageController extends StateNotifier<String> {
  final LanguageStore store;
  bool _saving = false;
  LanguageController(this.store, String initial) : super(initial);
  Future<void> select(String language) async {
    if (_saving || language == state) return;
    if (!['es', 'en'].contains(language)) throw ArgumentError.value(language);
    _saving = true;
    try {
      await store.save(language);
      state = language;
    } finally {
      _saving = false;
    }
  }
}
