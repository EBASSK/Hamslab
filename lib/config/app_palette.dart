import 'package:flutter/material.dart';

/// Paletas independientes del modo claro/oscuro. Los IDs se persisten como texto
/// para conservar las preferencias anteriores al ampliar o agrupar las opciones.
enum AppPalette {
  original('original', 'Hamslab Original', 'Oscuras y tecnológicas', [
    Color(0xFF111827),
    Color(0xFF2563EB),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFF3F4F6),
  ]),
  winter('winter', 'Bruma invernal', 'Frías', [
    Color(0xFF313C45),
    Color(0xFF4F6271),
    Color(0xFF778CA4),
    Color(0xFFB3BFCB),
    Color(0xFFD5DBE2),
  ]),
  ocean('ocean', 'Océano profundo', 'Frías', [
    Color(0xFF01162B),
    Color(0xFF00385A),
    Color(0xFF6A90B4),
    Color(0xFF94A2BF),
    Color(0xFFD2DBEB),
  ]),
  shallow('shallow', 'Mar sereno', 'Frías', [
    Color(0xFF12284B),
    Color(0xFF405974),
    Color(0xFF899FBC),
    Color(0xFFA3B6CA),
    Color(0xFFCCD3E0),
  ]),
  midnight('midnight', 'Medianoche', 'Frías', [
    Color(0xFF171A30),
    Color(0xFF292F50),
    Color(0xFF515B82),
    Color(0xFF929BB9),
    Color(0xFFE1E4EF),
  ]),
  arctic('arctic', 'Ártico', 'Frías', [
    Color(0xFF253C4B),
    Color(0xFF52798D),
    Color(0xFF83AFC0),
    Color(0xFFB9D5DF),
    Color(0xFFEDF6F8),
  ]),
  oasis('oasis', 'Oasis sereno', 'Naturales', [
    Color(0xFF3B584B),
    Color(0xFF52796C),
    Color(0xFF819B85),
    Color(0xFFC3C0AA),
    Color(0xFFEFEADA),
  ]),
  aurora('aurora', 'Aurora', 'Naturales', [
    Color(0xFF163B3A),
    Color(0xFF287C78),
    Color(0xFF55AFA0),
    Color(0xFFA6D8C9),
    Color(0xFFE8F5EF),
  ]),
  terracotta('terracotta', 'Terracota', 'Naturales', [
    Color(0xFF49302D),
    Color(0xFFA65D4E),
    Color(0xFFC98268),
    Color(0xFFDDB69B),
    Color(0xFFF5E9DC),
  ]),
  matcha('matcha', 'Matcha', 'Naturales', [
    Color(0xFF34402C),
    Color(0xFF65794D),
    Color(0xFF91A66B),
    Color(0xFFC3D0A2),
    Color(0xFFEFF2DF),
  ]),
  coralReef('coralReef', 'Arrecife de coral', 'Naturales', [
    Color(0xFF263C46),
    Color(0xFF287F83),
    Color(0xFF54B5A8),
    Color(0xFFA0D8C9),
    Color(0xFFE8F4E9),
  ]),
  sakura('sakura', 'Sakura', 'Pastel', [
    Color(0xFF492E3D),
    Color(0xFFA45D7A),
    Color(0xFFCC89A3),
    Color(0xFFE4BCCD),
    Color(0xFFF8EDF2),
  ]),
  peach('peach', 'Melocotón', 'Pastel', [
    Color(0xFF50352F),
    Color(0xFFB66D58),
    Color(0xFFD9977D),
    Color(0xFFEBC1A9),
    Color(0xFFFBEEE5),
  ]),
  lavenderDream('lavenderDream', 'Sueño de lavanda', 'Pastel', [
    Color(0xFF352C4A),
    Color(0xFF71618F),
    Color(0xFFA393C5),
    Color(0xFFCFC4E4),
    Color(0xFFF1EDF8),
  ]),
  amethyst('amethyst', 'Amatista', 'Pastel', [
    Color(0xFF30243F),
    Color(0xFF654C78),
    Color(0xFF9275AD),
    Color(0xFFC4B1D5),
    Color(0xFFF0EAF5),
  ]),
  solar('solar', 'Solar', 'Pastel', [
    Color(0xFF40301B),
    Color(0xFF9A681F),
    Color(0xFFD49A36),
    Color(0xFFEBCB83),
    Color(0xFFFBF3DE),
  ]),
  graphite('graphite', 'Grafito', 'Oscuras y tecnológicas', [
    Color(0xFF20252B),
    Color(0xFF46515D),
    Color(0xFF74818C),
    Color(0xFFAEB8C1),
    Color(0xFFE9EDF0),
  ]),
  cyberMint('cyberMint', 'Cyber Mint', 'Oscuras y tecnológicas', [
    Color(0xFF172C35),
    Color(0xFF176B70),
    Color(0xFF32A6A0),
    Color(0xFF83D5C5),
    Color(0xFFE0F5EF),
  ]),
  obsidian('obsidian', 'Obsidiana', 'Oscuras y tecnológicas', [
    Color(0xFF191919),
    Color(0xFF383838),
    Color(0xFF696969),
    Color(0xFFA6A6A6),
    Color(0xFFEAEAEA),
  ]),
  crimson('crimson', 'Carmesí', 'Oscuras y tecnológicas', [
    Color(0xFF3D2028),
    Color(0xFF842F42),
    Color(0xFFB65365),
    Color(0xFFD69AA3),
    Color(0xFFF5E8E9),
  ]);

  const AppPalette(this.id, this.label, this.category, this.colors);
  final String id;
  final String label;
  final String category;

  /// Cinco colores exactos de la propuesta. El tema asigna roles legibles;
  /// la paleta original contiene acentos y no es una escala de luminosidad.
  final List<Color> colors;
  Color get darkest => colors[0];
  Color get primary => colors[1];
  Color get secondary => colors[2];
  Color get accent => colors[3];
  Color get lightest => colors[4];

  static const categories = [
    'Frías',
    'Naturales',
    'Pastel',
    'Oscuras y tecnológicas'
  ];
  static List<AppPalette> getByCategory(String category) =>
      values.where((palette) => palette.category == category).toList();

  /// Una preferencia desconocida conserva la apariencia original de Hamslab.
  static AppPalette fromStorage(Object? value) => values.firstWhere(
        (palette) => palette.id == value,
        orElse: () => original,
      );
}
