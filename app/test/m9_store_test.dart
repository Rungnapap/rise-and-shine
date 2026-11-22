import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:rise_and_shine/features/unlock/store.dart';

import 'helpers.dart';

/// Stands in for Google Play billing.
class FakeBilling implements Billing {
  final updates = StreamController<List<PurchaseDetails>>.broadcast();
  bool available = true;
  bool hasProduct = true;

  /// What Google answers when the grown-up pays (null = no answer yet).
  List<PurchaseDetails>? answerToBuy;

  /// What Google finds as earlier purchases.
  List<PurchaseDetails> earlier = [];
  final completed = <PurchaseDetails>[];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => updates.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async => ProductDetailsResponse(
        productDetails: [
          if (hasProduct)
            ProductDetails(
              id: PlayStore.productId,
              title: 'Full version',
              description: '',
              price: '฿149.00',
              rawPrice: 149,
              currencyCode: 'THB',
            ),
        ],
        notFoundIDs: [],
      );

  @override
  Future<bool> buyNonConsumable(ProductDetails product) async {
    final a = answerToBuy;
    if (a != null) scheduleMicrotask(() => updates.add(a));
    return true;
  }

  @override
  Future<void> restorePurchases() async => scheduleMicrotask(() => updates.add(earlier));

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async => completed.add(purchase);
}

PurchaseDetails googlePurchase({
  required PurchaseStatus status,
  PurchaseStateWrapper state = PurchaseStateWrapper.purchased,
  bool acknowledged = false,
}) =>
    GooglePlayPurchaseDetails(
      productID: PlayStore.productId,
      purchaseID: 'order-1',
      verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: 'token', source: 'google_play'),
      transactionDate: '0',
      status: status,
      billingClientPurchase: PurchaseWrapper(
        orderId: 'order-1',
        packageName: 'app.lem.rise_and_shine',
        purchaseTime: 0,
        purchaseToken: 'token',
        signature: '',
        products: const [PlayStore.productId],
        isAutoRenewing: false,
        originalJson: '{}',
        isAcknowledged: acknowledged,
        purchaseState: state,
      ),
    );

void main() {
  group('Google Play payment (PAY-2)', () {
    test('shows the price Google gives, or nothing without Google Play', () async {
      final billing = FakeBilling();
      expect(await PlayStore(billing).price(), '฿149.00');
      expect(await PlayStore(FakeBilling()..available = false).price(), isNull);
      expect(await PlayStore(FakeBilling()..hasProduct = false).price(), isNull);
    });

    test('paying unlocks and confirms the purchase to Google', () async {
      final billing = FakeBilling()..answerToBuy = [googlePurchase(status: PurchaseStatus.purchased)];
      final store = PlayStore(billing);
      var unlocked = false;
      store.onOwned(() => unlocked = true);
      expect(await store.buy(), BuyResult.owned);
      expect(unlocked, isTrue);
      expect(billing.completed, hasLength(1), reason: 'Google refunds unconfirmed purchases');
    });

    test('a waiting payment does not unlock yet, and unlocks when paid', () async {
      final billing = FakeBilling()
        ..answerToBuy = [googlePurchase(status: PurchaseStatus.pending, state: PurchaseStateWrapper.pending)];
      final store = PlayStore(billing);
      var unlocked = false;
      store.onOwned(() => unlocked = true);
      expect(await store.buy(), BuyResult.pending);
      expect(unlocked, isFalse);
      expect(billing.completed, isEmpty);

      billing.updates.add([googlePurchase(status: PurchaseStatus.purchased)]);
      await pumpEventQueue();
      expect(unlocked, isTrue);
    });

    test('closing the payment sheet or an error does not unlock', () async {
      final cancel = FakeBilling()..answerToBuy = [googlePurchase(status: PurchaseStatus.canceled)];
      expect(await PlayStore(cancel).buy(), BuyResult.cancelled);
      final error = FakeBilling()..answerToBuy = [googlePurchase(status: PurchaseStatus.error)];
      expect(await PlayStore(error).buy(), BuyResult.failed);
      expect(await PlayStore(FakeBilling()..available = false).buy(), BuyResult.failed);
    });

    test('"I already bought it" finds an earlier purchase', () async {
      final billing = FakeBilling()
        ..earlier = [googlePurchase(status: PurchaseStatus.restored, acknowledged: true)];
      expect(await PlayStore(billing).restore(), isTrue);
      expect(billing.completed, isEmpty, reason: 'already confirmed');
      expect(await PlayStore(FakeBilling()).restore(), isFalse);
    });

    test('a waiting payment found later is not counted as bought', () async {
      final billing = FakeBilling()
        ..earlier = [googlePurchase(status: PurchaseStatus.restored, state: PurchaseStateWrapper.pending)];
      expect(await PlayStore(billing).restore(), isFalse);
    });

    testWidgets('the app finds an earlier purchase by itself when it starts', (tester) async {
      final billing = FakeBilling()
        ..earlier = [googlePurchase(status: PurchaseStatus.restored, acknowledged: true)];
      final app = await startApp(tester, full: false, store: PlayStore(billing));
      await tester.pumpAndSettle();
      expect(app.prefs.getBool('full'), isTrue);
      await backToMenu(tester);
      expect(lockOn('myDay'), findsNothing, reason: 'my day is unlocked');
      expect(find.byKey(const ValueKey('door-myDay')), findsOneWidget);
    });

    testWidgets('a waiting payment shows a calm note in the grown-up area', (tester) async {
      final billing = FakeBilling()
        ..answerToBuy = [googlePurchase(status: PurchaseStatus.pending, state: PurchaseStateWrapper.pending)];
      final app = await startApp(tester, full: false, store: PlayStore(billing));
      await openGrownUps(tester);
      await tapVisible(tester, find.text('Full version').first);
      expect(find.text('Buy for ฿149.00'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('buy')));
      expect(find.textContaining('The payment is waiting'), findsOneWidget);
      expect(app.prefs.getBool('full'), isNot(isTrue));
    });
  });
}
