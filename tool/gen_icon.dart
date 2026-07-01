// One-off tool: generate windows/runner/resources/app_icon.ico from a source
// image, keeping aspect ratio on a transparent square canvas.
// Run with: dart run tool/gen_icon.dart <source-image>
import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final source = args.isNotEmpty
      ? args[0]
      : 'marketpossystem-main/images/Saba.jpg';
  final src = img.decodeImage(File(source).readAsBytesSync());
  if (src == null) {
    stderr.writeln('Could not decode image: $source');
    exit(1);
  }

  const size = 256;
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  // Fully transparent background.
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  // Resize the logo to fit inside the square while keeping aspect ratio.
  final scale = size / (src.width > src.height ? src.width : src.height);
  final w = (src.width * scale).round().clamp(1, size);
  final h = (src.height * scale).round().clamp(1, size);
  final resized = img.copyResize(src, width: w, height: h);
  img.compositeImage(
    canvas,
    resized,
    dstX: ((size - w) / 2).round(),
    dstY: ((size - h) / 2).round(),
  );

  final ico = img.encodeIco(canvas);
  final out = File('windows/runner/resources/app_icon.ico');
  out.writeAsBytesSync(ico);
  stdout.writeln('Wrote ${out.path} (${ico.length} bytes) from $source');
}
