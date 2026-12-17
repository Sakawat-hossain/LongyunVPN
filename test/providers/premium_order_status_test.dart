import 'package:longyunvpn/providers/premium.dart';
import 'package:test/test.dart';

/// "I've paid" used to call refreshStatus alone, which answers for the account
/// and not for the order. Anyone who already held an active plan — a renewal,
/// an upgrade, anyone buying a second time — pressed it, was told the purchase
/// had gone through, had the pending banner cleared and was sent to the
/// dashboard, while the order sat unpaid on the panel with no route back to it.
///
/// The panel has always been able to answer this: getOrderStatus existed and was
/// never called. This is the mapping from its answer to what the user is told.
void main() {
  group('PremiumNotifier.resultForStatus', () {
    test('only a completed order (3) counts as activated', () {
      expect(
        PremiumNotifier.resultForStatus(3),
        PendingOrderResult.activated,
      );
    });

    test('an order absorbed as upgrade credit (4) maps to credited, not activated', () {
      expect(
        PremiumNotifier.resultForStatus(4),
        PendingOrderResult.credited,
      );
    });

    test('an unpaid order is never reported as activated', () {
      expect(PremiumNotifier.resultForStatus(0), PendingOrderResult.unpaid);
    });

    test('a payment still settling says so rather than claiming success', () {
      expect(
        PremiumNotifier.resultForStatus(1),
        PendingOrderResult.processing,
      );
    });

    test('a cancelled order is reported as cancelled', () {
      expect(PremiumNotifier.resultForStatus(2), PendingOrderResult.cancelled);
    });

    test('an unreadable answer (-1) is treated as unknown, distinct from unpaid', () {
      expect(PremiumNotifier.resultForStatus(-1), PendingOrderResult.unknown);
    });

    test('a status the panel has not invented yet is treated as unknown', () {
      for (final status in [5, 9, 42, -7]) {
        expect(
          PremiumNotifier.resultForStatus(status),
          PendingOrderResult.unknown,
          reason: 'status $status must not activate anything',
        );
      }
    });

    test('activated is reachable ONLY from status 3', () {
      final activating = [
        for (var status = -5; status <= 20; status++)
          if (PremiumNotifier.resultForStatus(status) ==
              PendingOrderResult.activated)
            status,
      ];
      expect(activating, [3]);
    });
  });
}
