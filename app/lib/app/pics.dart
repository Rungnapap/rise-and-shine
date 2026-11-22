import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'moving_pics.dart';
import 'moving_pics_data.dart';

/// One of the binder's own pictures (assets/pics, copied from the printable
/// binder by tool/export_binder_pics.js). Names are the binder's, e.g.
/// 'partly-cloudy', 'wash-hands', 'animal-owl'.
///
/// Drawn as a sticker (a thick white border and a soft shadow, inside [size])
/// unless [sticker] is false. Pictures with a moving part (moving_pics_data.dart)
/// play it once when they appear and again when tapped, unless [moves] is false.
class Pic extends StatelessWidget {
  const Pic(this.name, {super.key, required this.size, this.sticker = true, this.moves = true});

  final String name;
  final double size;
  final bool sticker;
  final bool moves;

  @override
  Widget build(BuildContext context) {
    final moving = moves ? movingPics[name] : null;
    if (moving != null) return MovingPicture(name: name, pic: moving, size: size, sticker: sticker);
    if (!sticker) {
      return SvgPicture.asset('assets/pics/$name.svg', width: size, height: size, excludeFromSemantics: true);
    }
    return StickerPicture(name: name, size: size);
  }
}

// --- The sticker look --------------------------------------------------------
// The picture is drawn a little smaller than its box, so the white border fits
// inside the box and every screen keeps its layout. The soft shadow may spill
// a little outside the box, like a real sticker's.

/// How big the picture itself is, as part of the box.
const stickerArt = 1 / 1.09;

/// How thick the white border is, as part of the box (4.5 % of the picture).
const stickerBorder = 0.045 * stickerArt;

/// How far the shadow can reach outside the box, as part of the box.
const _margin = 4.6 * stickerBorder;

/// Where the picture itself sits in a box of [size].
Rect stickerArtRect(double size) =>
    Rect.fromLTWH(stickerBorder * size, stickerBorder * size, stickerArt * size, stickerArt * size);

/// Loaded pictures and ready-made sticker images, so the many copies of each
/// picture (for the border) are drawn once, not on every frame.
abstract final class PicImages {
  static final _pictures = <String, PictureInfo>{};
  static final _loading = <String, Future<PictureInfo>>{};
  static final _images = <String, ui.Image>{};
  static var _bytes = 0;

  /// The most memory the ready-made images may use; the oldest are dropped.
  static const _budget = 48 << 20;

  /// The picture [asset] ('lc-bus', 'parts/lc-bus-0'), if it is loaded.
  static PictureInfo? picture(String asset) => _pictures[asset];

  /// Loads the picture [asset].
  static Future<PictureInfo> load(String asset) => _loading.putIfAbsent(asset, () async {
    final info = await vg.loadPicture(SvgAssetLoader('assets/pics/$asset.svg'), null);
    _pictures[asset] = info;
    return info;
  });

  /// Reads in every object picture and part, one at a time with a pause in
  /// between, so the screen stays smooth. Story scenes are read when needed.
  static Future<void> preloadAll() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final names = [
        for (final a in manifest.listAssets())
          if (a.startsWith('assets/pics/') && a.endsWith('.svg') && !RegExp(r'/st-\d+\.svg$').hasMatch(a))
            a.substring('assets/pics/'.length, a.length - '.svg'.length),
      ];
      // Moving pictures and their parts first: they wait for all their parts.
      names.sort((a, b) => (b.contains('parts/') ? 1 : 0).compareTo(a.contains('parts/') ? 1 : 0));
      for (final name in names) {
        await load(name);
        await Future<void>.delayed(const Duration(milliseconds: 8));
      }
    } catch (_) {
      // Pictures are then read when they are first shown.
    }
  }

  /// The image side in pixels for a box of [size]: rounded up, so a picture
  /// that changes size a little does not make a new image every frame.
  static int pixels(double size, double ratio) => max(16, ((size * (1 + 2 * _margin) * ratio) / 16).ceil() * 16);

  /// The sticker of [name] as an image [px] pixels wide (box plus shadow
  /// margin), or null while the picture is still loading. With [borderOf]
  /// (loaded parts of the picture) it gives only the shadow and the white
  /// border of those parts (the parts that stay still), for a picture whose parts are drawn on top while
  /// they move.
  static ui.Image? sticker(String name, int px, {List<String>? borderOf}) {
    final key = '$name@$px@${borderOf?.join(',')}';
    final hit = _images.remove(key);
    if (hit != null) return _images[key] = hit;
    final info = _pictures[name];
    if (info == null) return null;
    final border = borderOf == null ? [info] : [for (final a in borderOf) _pictures[a]!];
    final image = _drawSticker(info, border, px, withArt: borderOf == null);
    _images[key] = image;
    _bytes += px * px * 4;
    while (_bytes > _budget && _images.length > 1) {
      final old = _images.remove(_images.keys.first)!;
      _bytes -= old.width * old.height * 4;
    }
    return image;
  }

  static ui.Image _drawSticker(PictureInfo info, List<PictureInfo> border, int px, {required bool withArt}) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    // One box in pixels, and where the box starts in the image.
    final unit = px / (1 + 2 * _margin);
    final origin = Offset(_margin * unit, _margin * unit);
    final b = stickerBorder * unit;
    final art = stickerArtRect(unit).shift(origin);
    void draw(Offset o) => drawPicture(canvas, info, art.shift(o));

    // Soft shadow, a little lower: 12 grey copies around the picture, blurred.
    canvas.saveLayer(null, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: b * 0.8, sigmaY: b * 0.8));
    for (var i = 0; i < 12; i++) {
      canvas.saveLayer(null, Paint()..colorFilter = const ColorFilter.mode(Color(0x33000000), BlendMode.srcIn));
      for (final part in border) {
        drawPicture(canvas, part, art.shift(Offset.fromDirection(i * pi / 6, b) + Offset(0, b * 0.9)));
      }
      canvas.restore();
    }
    canvas.restore();
    // White border: 16 white copies around the picture.
    for (final part in border) {
      drawBorder(canvas, part, art, b);
    }
    if (withArt) draw(Offset.zero);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(px, px);
    picture.dispose();
    return image;
  }

  /// Draws a ready-made sticker image for a box of [size] at the canvas origin.
  static void paintSticker(Canvas canvas, ui.Image image, double size) {
    final m = _margin * size;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(-m, -m, size + 2 * m, size + 2 * m),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}

/// Draws [info] into [rect], kept inside its own view box like SvgPicture does.
void drawPicture(Canvas canvas, PictureInfo info, Rect rect, {bool clip = true}) {
  canvas.save();
  if (clip) canvas.clipRect(rect);
  canvas.translate(rect.left, rect.top);
  canvas.scale(rect.width / info.size.width, rect.height / info.size.height);
  canvas.drawPicture(info.picture);
  canvas.restore();
}

/// The sticker's white border of [info] drawn into [rect]: 16 white copies
/// around it, [b] away.
void drawBorder(Canvas canvas, PictureInfo info, Rect rect, double b, {bool clip = true}) {
  canvas.saveLayer(null, Paint()..colorFilter = const ColorFilter.mode(Colors.white, BlendMode.srcIn));
  for (var i = 0; i < 16; i++) {
    drawPicture(canvas, info, rect.shift(Offset.fromDirection(i * pi / 8, b)), clip: clip);
  }
  canvas.restore();
}

/// A picture with the sticker look, drawn from a ready-made image.
class StickerPicture extends StatefulWidget {
  const StickerPicture({super.key, required this.name, required this.size});

  final String name;
  final double size;

  @override
  State<StickerPicture> createState() => _StickerPictureState();
}

class _StickerPictureState extends State<StickerPicture> {
  @override
  Widget build(BuildContext context) {
    final px = PicImages.pixels(widget.size, MediaQuery.devicePixelRatioOf(context));
    final image = PicImages.sticker(widget.name, px);
    if (image == null) {
      final name = widget.name;
      PicImages.load(name).then((_) {
        if (mounted && name == widget.name) setState(() {});
      }, onError: (Object _) {});
    }
    return SizedBox.square(
      dimension: widget.size,
      child: image == null ? null : CustomPaint(painter: StickerPainter(image)),
    );
  }
}

/// Paints a ready-made sticker image into its box.
class StickerPainter extends CustomPainter {
  StickerPainter(this.image);

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) => PicImages.paintSticker(canvas, image, size.width);

  @override
  bool shouldRepaint(StickerPainter old) => old.image != image;
}
