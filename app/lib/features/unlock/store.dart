import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings.dart';
import '../../core/storage.dart';
import '../calendar/domain/calendar_steps.dart';

/// Buying the full version once (PAY-2) through the app store.
abstract class PurchaseStore {
  /// The price as the store shows it ("฿149"), or null when buying is not
  /// available (no store connection, or not set up yet).
  Future<String?> price();

  /// true = bought (or already owned).
  Future<bool> buy();

  /// true = an earlier purchase was found.
  Future<bool> restore();
}

/// Used until the store account is set up (see docs/LAUNCH_CHECKLIST.md).
class UnavailableStore implements PurchaseStore {
  @override
  Future<String?> price() async => null;

  @override
  Future<bool> buy() async => false;

  @override
  Future<bool> restore() async => false;
}

/// For trying the unlock on a test phone without paying:
///   flutter run --dart-define=FAKE_STORE=true
class FakeStore implements PurchaseStore {
  @override
  Future<String?> price() async => '฿149';

  @override
  Future<bool> buy() async => true;

  @override
  Future<bool> restore() async => false;
}

final storeProvider = Provider<PurchaseStore>((ref) => UnavailableStore());

/// Whether this tablet has the full version. Remembered on the tablet, so it
/// works offline after buying.
class FullController extends Notifier<bool> {
  static const _key = 'full';

  @override
  bool build() => ref.read(prefsProvider).getBool(_key) ?? false;

  void _unlock() {
    state = true;
    ref.read(prefsProvider).setBool(_key, true);
  }

  Future<bool> buy() async {
    final ok = await ref.read(storeProvider).buy();
    if (ok) _unlock();
    return ok;
  }

  Future<bool> restore() async {
    final ok = await ref.read(storeProvider).restore();
    if (ok) _unlock();
    return ok;
  }
}

final fullProvider = NotifierProvider<FullController, bool>(FullController.new);

/// What the free version includes (PAY-1): the calendar and the weather, at Level 1.
bool partAllowed(MorningPart part, {required bool full}) => full || part.index <= MorningPart.weather.index;

Level levelAllowed(Level level, {required bool full}) => full ? level : Level.match;
