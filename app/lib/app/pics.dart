import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One of the binder's own pictures (assets/pics, copied from the printable
/// binder by tool/export_binder_pics.js). Names are the binder's, e.g.
/// 'partly-cloudy', 'wash-hands', 'animal-owl'.
class Pic extends StatelessWidget {
  const Pic(this.name, {super.key, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/pics/$name.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
