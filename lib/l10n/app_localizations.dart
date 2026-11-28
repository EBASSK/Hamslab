import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Traducciones locales de presentación. El español sigue siendo el respaldo;
/// los datos del modelo, las notas y el contenido guardado no se reescriben.
class AppLocalizations {
  final String language;
  final Map<String, String> messages;
  AppLocalizations(this.language, [this.messages = const {}]);
  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations('es');
  static const delegate = _AppDelegate();

  String translate(String source) {
    if (language != 'en') return source;
    final exact = messages[source];
    if (exact != null) return exact;
    // Plantillas ancladas: traducen valores dinámicos sin sustituir fragmentos
    // dentro de nombres, URLs, notas o identificadores de almacenamiento.
    for (final entry
        in messages.entries.where((e) => e.key.contains('{value}'))) {
      final pieces = entry.key.split('{value}');
      if (pieces.length != 2) continue;
      final match = RegExp(
              '^${RegExp.escape(pieces[0])}(.+)${RegExp.escape(pieces[1])}\$',
              dotAll: true)
          .firstMatch(source);
      if (match != null) {
        return entry.value.replaceAll('{value}', translate(match.group(1)!));
      }
    }
    if (source.contains(' · ')) {
      return source.split(' · ').map(translate).join(' · ');
    }
    if (source.contains('\n')) {
      return source.split('\n').map(translate).join('\n');
    }
    if (source.startsWith('• ')) return '• ${translate(source.substring(2))}';
    final step = RegExp(r'^(\d+\. )(.*)$').firstMatch(source);
    if (step != null) return '${step.group(1)}${translate(step.group(2)!)}';
    return source;
  }
}

String tr(BuildContext context, String value) =>
    AppLocalizations.of(context).translate(value);

class _AppDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppDelegate();
  @override
  bool isSupported(Locale locale) => ['es', 'en'].contains(locale.languageCode);
  @override
  Future<AppLocalizations> load(Locale locale) {
    if (locale.languageCode == 'es') {
      return SynchronousFuture(AppLocalizations('es'));
    }
    return rootBundle.loadString('assets/l10n/en.json').then((source) {
      final data = jsonDecode(source) as Map<String, dynamic>;
      return AppLocalizations('en', data.cast<String, String>());
    });
  }

  @override
  bool shouldReload(_AppDelegate old) => false;
}

/// Texto de interfaz traducido al construir, conservando estilos, escalado y
/// semántica de Flutter. Para notas libres se utiliza Text sin traducción.
class AppText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;
  const AppText(this.data,
      {super.key,
      this.style,
      this.textAlign,
      this.maxLines,
      this.overflow,
      this.softWrap,
      this.semanticsLabel});
  @override
  Widget build(BuildContext context) => Text(tr(context, data),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel:
          semanticsLabel == null ? null : tr(context, semanticsLabel!));
}
