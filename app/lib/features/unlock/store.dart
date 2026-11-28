import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show PurchaseStateWrapper;
import 'package:in_app_purchase_android/in_app_purchase_android.dart' show GooglePlayPurchaseDetails;

import '../../app/settings.dart';
import '../../core/storage.dart';
import '../calendar/domain/calendar_steps.dart';
import 'review_code.dart';

/// How a purchase ended.
enum BuyResult {
  /// Paid: everything is unlocked.
  owned,

  /// Paid later (for example cash at a shop). Unlocks by itself when done.
  pending,

  /// The grown-up closed Google's payment sheet.
  cancelled,

  /// Something went wrong (no internet, Google Play missing...).
  failed,
}

/// Buying the full version once (PAY-2) through the app store.
abstract class PurchaseStore {
  /// The price as the store shows it ("฿149"), or null when buying is not
  /// available (no store connection, or not set up yet).
  Future<String?> price();

  Future<BuyResult> buy();

  /// true = an earlier purchase was found.
  Future<bool> restore();

  /// [unlock] is called when a purchase finishes on its own: a waiting
  /// payment that is now paid, or a purchase found when the app starts.
  void onOwned(void Function() unlock) {}
}

/// Used when no store is connected.
class UnavailableStore extends PurchaseStore {
  @override
  Future<String?> price() async => null;

  @override
  Future<BuyResult> buy() async => BuyResult.failed;

  @override
  Future<bool> restore() async => false;
}

/// For trying the unlock on a test phone without paying:
///   flutter run --dart-define=FAKE_STORE=true
class FakeStore extends PurchaseStore {
  @override
  Future<String?> price() async => '฿149';

  @override
  Future<BuyResult> buy() async => BuyResult.owned;

  @override
  Future<bool> restore() async => false;
}

/// The parts of Google Play billing the app uses (so tests can stand in for it).
abstract class Billing {
  Stream<List<PurchaseDetails>> get purchaseStream;
  Future<bool> isAvailable();
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids);
  Future<bool> buyNonConsumable(ProductDetails product);
  Future<void> restorePurchases();
  Future<void> completePurchase(PurchaseDetails purchase);
}

class GoogleBilling implements Billing {
  final _iap = InAppPurchase.instance;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  @override
  Future<bool> isAvailable() => _iap.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) => _iap.queryProductDetails(ids);

  @override
  Future<bool> buyNonConsumable(ProductDetails product) =>
      _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));

  @override
  Future<void> restorePurchases() => _iap.restorePurchases();

  @override
  Future<void> completePurchase(PurchaseDetails purchase) => _iap.completePurchase(purchase);
}

/// The real Google Play store. One-time product [productId], made in Play Console.
/// Purchases are checked on the tablet only (there is no server); that is
/// enough for a one-time payment of this size.
class PlayStore extends PurchaseStore {
  PlayStore([Billing? billing]) : _billing = billing ?? GoogleBilling() {
    _billing.purchaseStream.listen(_onUpdates, onError: (Object _) => _finishBuy(BuyResult.failed));
  }

  static const productId = 'full_version';

  final Billing _billing;
  ProductDetails? _product;
  void Function()? _unlock;
  Completer<BuyResult>? _buying;
  Completer<bool>? _restoring;

  @override
  void onOwned(void Function() unlock) => _unlock = unlock;

  Future<ProductDetails?> _load() async {
    if (_product != null) return _product;
    try {
      if (!await _billing.isAvailable()) return null;
      final r = await _billing.queryProductDetails({productId});
      if (r.productDetails.isEmpty) return null;
      return _product = r.productDetails.first;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> price() async => (await _load())?.price;

  @override
  Future<BuyResult> buy() async {
    final product = await _load();
    if (product == null) return BuyResult.failed;
    final done = _buying = Completer<BuyResult>();
    try {
      if (!await _billing.buyNonConsumable(product)) {
        _buying = null;
        return BuyResult.failed;
      }
    } catch (_) {
      _buying = null;
      return BuyResult.failed;
    }
    // Google's payment sheet answers through purchaseStream.
    return done.future.timeout(const Duration(minutes: 15), onTimeout: () {
      _buying = null;
      return BuyResult.failed;
    });
  }

  @override
  Future<bool> restore() async {
    try {
      if (!await _billing.isAvailable()) return false;
      final found = _restoring = Completer<bool>();
      await _billing.restorePurchases();
      return await found.future.timeout(const Duration(seconds: 15), onTimeout: () => false);
    } catch (_) {
      return false;
    } finally {
      _restoring = null;
    }
  }

  void _finishBuy(BuyResult result) {
    final c = _buying;
    _buying = null;
    if (c != null && !c.isCompleted) c.complete(result);
  }

  /// Google lists past purchases as "restored" even while the payment is still
  /// waiting, so look at the real state underneath.
  static bool _paid(PurchaseDetails p) {
    if (p is GooglePlayPurchaseDetails) {
      return p.billingClientPurchase.purchaseState == PurchaseStateWrapper.purchased;
    }
    return true;
  }

  Future<void> _onUpdates(List<PurchaseDetails> purchases) async {
    var owned = false;
    for (final p in purchases) {
      if (p.productID != productId) continue;
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (_paid(p)) {
            owned = true;
            _unlock?.call();
            _finishBuy(BuyResult.owned);
            // Google refunds purchases that are not confirmed within 3 days.
            if (p.pendingCompletePurchase) {
              try {
                await _billing.completePurchase(p);
              } catch (_) {
                // Tried again next time the app starts.
              }
            }
          } else {
            _finishBuy(BuyResult.pending);
          }
        case PurchaseStatus.pending:
          _finishBuy(BuyResult.pending);
        case PurchaseStatus.canceled:
          _finishBuy(BuyResult.cancelled);
        case PurchaseStatus.error:
          _finishBuy(BuyResult.failed);
      }
    }
    final r = _restoring;
    if (r != null && !r.isCompleted) r.complete(owned);
  }
}

final storeProvider = Provider<PurchaseStore>((ref) => UnavailableStore());

/// Whether this tablet has the full version. Remembered on the tablet, so it
/// works offline after buying.
class FullController extends Notifier<bool> {
  static const _key = 'full';

  @override
  bool build() {
    final store = ref.read(storeProvider);
    store.onOwned(_unlock);
    final owned = ref.read(prefsProvider).getBool(_key) ?? false;
    // Finds a purchase made on this Google account before (a new tablet, the
    // app installed again) or a waiting payment that is now paid. Quietly does
    // nothing without internet.
    if (!owned) Future.microtask(store.restore);
    return owned;
  }

  void _unlock() {
    if (state) return;
    state = true;
    ref.read(prefsProvider).setBool(_key, true);
  }

  Future<BuyResult> buy() async {
    final result = await ref.read(storeProvider).buy();
    if (result == BuyResult.owned) _unlock();
    return result;
  }

  Future<bool> restore() async {
    final ok = await ref.read(storeProvider).restore();
    if (ok) _unlock();
    return ok;
  }

  /// The reviewer code (review_code.dart). true = right code, now unlocked.
  bool unlockWithCode(String input, {String hash = reviewCodeHash}) {
    if (!reviewCodeMatches(input, hash: hash)) return false;
    _unlock();
    return true;
  }
}

final fullProvider = NotifierProvider<FullController, bool>(FullController.new);

/// What the free version includes (PAY-1): the calendar and the weather, at Level 1.
bool partAllowed(MorningPart part, {required bool full}) => full || part.index <= MorningPart.weather.index;

Level levelAllowed(Level level, {required bool full}) => full ? level : Level.match;
