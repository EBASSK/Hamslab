import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;

/// Genera los tamaños exigidos por cada plataforma desde el logo original.
/// Conserva la proporción y completa con negro, sin recortar la ilustración.
void main() {
  final original = img.decodeImage(
      File('assets/imagenes/hamslab_source.jpeg').readAsBytesSync())!;
  img.Image square(int size) {
    final canvas = img.Image(width: size, height: size);
    img.fill(canvas, color: img.ColorRgb8(0, 0, 0));
    final scale = size /
        (original.width > original.height ? original.width : original.height);
    final resized = img.copyResize(original,
        width: (original.width * scale).round(),
        height: (original.height * scale).round(),
        interpolation: img.Interpolation.average);
    return img.compositeImage(canvas, resized,
        dstX: (size - resized.width) ~/ 2, dstY: (size - resized.height) ~/ 2);
  }

  void png(String path, int size) =>
      File(path).writeAsBytesSync(img.encodePng(square(size)));

  png('assets/imagenes/hamslab_logo.png', 1024);
  const densities = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192
  };
  for (final entry in densities.entries) {
    png('android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        entry.value);
  }
  for (final folder in [
    'ios/Runner/Assets.xcassets/AppIcon.appiconset',
    'macos/Runner/Assets.xcassets/AppIcon.appiconset'
  ]) {
    final manifest =
        jsonDecode(File('$folder/Contents.json').readAsStringSync());
    for (final entry in manifest['images']) {
      if (entry['filename'] == null) continue;
      final size = double.parse((entry['size'] as String).split('x').first);
      final scale =
          double.parse((entry['scale'] as String).replaceAll('x', ''));
      png('$folder/${entry['filename']}', (size * scale).round());
    }
  }
  for (final size in [192, 512]) {
    png('web/icons/Icon-$size.png', size);
    png('web/icons/Icon-maskable-$size.png', size);
  }
  png('web/favicon.png', 32);
  File('windows/runner/resources/app_icon.ico')
      .writeAsBytesSync(img.encodeIco(square(256)));
}
