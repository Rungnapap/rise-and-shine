// Made by tool/split_moving_pics.js: do not change by hand.
import 'package:flutter/widgets.dart';

import 'moving_pics.dart';

/// The pictures that have a moving part, cut into parts (assets/pics/parts).
const movingPics = <String, MovingPic>{
  'lc-bus': MovingPic(WholeMove.roll, Alignment.bottomCenter, [
    PicPart('parts/lc-bus-0', PartMove.bounce, 0.500, 0.448),
    PicPart('parts/lc-bus-1', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-bus-2', PartMove.bounce, 0.500, 0.448),
    PicPart('parts/lc-bus-3', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-bus-4', PartMove.bounce, 0.500, 0.448),
  ]),
  'lc-car': MovingPic(WholeMove.roll, Alignment.bottomCenter, [
    PicPart('parts/lc-car-0', PartMove.bounce, 0.500, 0.438),
    PicPart('parts/lc-car-1', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-car-2', PartMove.bounce, 0.500, 0.438),
    PicPart('parts/lc-car-3', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-car-4', PartMove.bounce, 0.500, 0.438),
  ]),
  'lc-van': MovingPic(WholeMove.roll, Alignment.bottomCenter, [
    PicPart('parts/lc-van-0', PartMove.bounce, 0.500, 0.445),
    PicPart('parts/lc-van-1', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-van-2', PartMove.bounce, 0.500, 0.445),
    PicPart('parts/lc-van-3', PartMove.still, 0.500, 0.500),
  ]),
  'lc-bike': MovingPic(WholeMove.roll, Alignment.bottomCenter, [
    PicPart('parts/lc-bike-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-bike-1', PartMove.bounce, 0.500, 0.403),
    PicPart('parts/lc-bike-2', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-bike-3', PartMove.bounce, 0.500, 0.403),
    PicPart('parts/lc-bike-4', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-bike-5', PartMove.bounce, 0.500, 0.403),
  ]),
  'lc-bee': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-bee-0', PartMove.flap, 0.484, 0.422),
    PicPart('parts/lc-bee-1', PartMove.flapBack, 0.563, 0.422),
    PicPart('parts/lc-bee-2', PartMove.still, 0.500, 0.500),
  ]),
  'lc-fish': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-fish-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-fish-1', PartMove.swish, 0.707, 0.500),
  ]),
  'lc-fan': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-fan-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-fan-1', PartMove.spin, 0.499, 0.397),
    PicPart('parts/lc-fan-2', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-fan-3', PartMove.spin, 0.499, 0.397),
    PicPart('parts/lc-fan-4', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-fan-5', PartMove.spin, 0.499, 0.397),
    PicPart('parts/lc-fan-6', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-fan-7', PartMove.spin, 0.499, 0.397),
    PicPart('parts/lc-fan-8', PartMove.still, 0.500, 0.500),
  ]),
  'lc-top': MovingPic(WholeMove.wobble, Alignment.bottomCenter, [
    PicPart('parts/lc-top-0', PartMove.still, 0.500, 0.500),
  ]),
  'lc-clock': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-clock-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-clock-1', PartMove.minute, 0.500, 0.500),
    PicPart('parts/lc-clock-2', PartMove.hour, 0.500, 0.500),
    PicPart('parts/lc-clock-3', PartMove.still, 0.500, 0.500),
  ]),
  'lc-kite': MovingPic(WholeMove.sway, Alignment.bottomCenter, [
    PicPart('parts/lc-kite-0', PartMove.still, 0.500, 0.500),
  ]),
  'lc-balloon': MovingPic(WholeMove.sway, Alignment.bottomCenter, [
    PicPart('parts/lc-balloon-0', PartMove.still, 0.500, 0.500),
  ]),
  'lc-flower': MovingPic(WholeMove.sway, Alignment.bottomCenter, [
    PicPart('parts/lc-flower-0', PartMove.still, 0.500, 0.500),
  ]),
  'lc-tree': MovingPic(WholeMove.sway, Alignment.bottomCenter, [
    PicPart('parts/lc-tree-0', PartMove.still, 0.500, 0.500),
  ]),
  'lc-leaf': MovingPic(WholeMove.sway, Alignment.bottomLeft, [
    PicPart('parts/lc-leaf-0', PartMove.still, 0.500, 0.500),
  ]),
  'lc-cat': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-cat-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-cat-1', PartMove.blink, 0.501, 0.512),
    PicPart('parts/lc-cat-2', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-cat-3', PartMove.blink, 0.501, 0.512),
    PicPart('parts/lc-cat-4', PartMove.still, 0.500, 0.500),
  ]),
  'lc-dog': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-dog-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-dog-1', PartMove.blink, 0.500, 0.412),
    PicPart('parts/lc-dog-2', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-dog-3', PartMove.blink, 0.500, 0.412),
    PicPart('parts/lc-dog-4', PartMove.still, 0.500, 0.500),
  ]),
  'lc-pig': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-pig-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-pig-1', PartMove.blink, 0.500, 0.440),
    PicPart('parts/lc-pig-2', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-pig-3', PartMove.blink, 0.500, 0.440),
  ]),
  'animal-owl': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/animal-owl-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/animal-owl-1', PartMove.blink, 0.500, 0.471),
    PicPart('parts/animal-owl-2', PartMove.still, 0.500, 0.500),
  ]),
  'lc-sun': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/lc-sun-0', PartMove.rays, 0.500, 0.500),
    PicPart('parts/lc-sun-1', PartMove.still, 0.500, 0.500),
    PicPart('parts/lc-sun-2', PartMove.rays, 0.500, 0.500),
    PicPart('parts/lc-sun-3', PartMove.blink, 0.607, 0.439),
    PicPart('parts/lc-sun-4', PartMove.rays, 0.500, 0.500),
  ]),
  'happy': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/happy-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/happy-1', PartMove.blink, 0.500, 0.429),
    PicPart('parts/happy-2', PartMove.still, 0.500, 0.500),
  ]),
  'worried': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/worried-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/worried-1', PartMove.blink, 0.500, 0.429),
    PicPart('parts/worried-2', PartMove.still, 0.500, 0.500),
  ]),
  'scared': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/scared-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/scared-1', PartMove.blink, 0.500, 0.443),
    PicPart('parts/scared-2', PartMove.still, 0.500, 0.500),
  ]),
  'sad': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/sad-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/sad-1', PartMove.tear, 0.650, 0.579),
  ]),
  'tired': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/tired-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/tired-1', PartMove.yawn, 0.500, 0.657),
    PicPart('parts/tired-2', PartMove.still, 0.500, 0.500),
  ]),
  'angry': MovingPic(WholeMove.shake, Alignment.center, [
    PicPart('parts/angry-0', PartMove.still, 0.500, 0.500),
  ]),
  'excited': MovingPic(WholeMove.hop, Alignment.bottomCenter, [
    PicPart('parts/excited-0', PartMove.still, 0.500, 0.500),
  ]),
  'calm': MovingPic(WholeMove.breathe, Alignment.center, [
    PicPart('parts/calm-0', PartMove.still, 0.500, 0.500),
  ]),
  'sick': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/sick-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/sick-1', PartMove.wiggle, 0.529, 0.643),
  ]),
  'silly': MovingPic(WholeMove.none, Alignment.center, [
    PicPart('parts/silly-0', PartMove.still, 0.500, 0.500),
    PicPart('parts/silly-1', PartMove.wiggle, 0.529, 0.629),
  ]),
};
