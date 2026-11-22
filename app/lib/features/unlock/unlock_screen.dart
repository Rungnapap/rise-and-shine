import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/tokens.dart';
import 'store.dart';

/// For grown-ups only (it is inside the locked grown-up area, PAY-3):
/// what the full version adds, and one payment to unlock it.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  late final Future<String?> _price = ref.read(storeProvider).price();
  bool _busy = false;
  String? _message;

  Future<void> _run(Future<String?> Function(AppLocalizations t) action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final t = AppLocalizations.of(context)!;
    String? message;
    try {
      message = await action(t);
    } catch (_) {
      message = t.fullFailed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  Future<String?> _buy(AppLocalizations t) async => switch (await ref.read(fullProvider.notifier).buy()) {
        BuyResult.owned => t.fullThanks,
        BuyResult.pending => t.fullPending,
        BuyResult.cancelled => null,
        BuyResult.failed => t.fullFailed,
      };

  Future<String?> _restore(AppLocalizations t) async =>
      await ref.read(fullProvider.notifier).restore() ? t.fullThanks : t.fullNothingToRestore;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final full = ref.watch(fullProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.fullTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (full)
              Text(t.fullOwned, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))
            else ...[
              Text(t.fullPitch, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              for (final line in [t.fullFeature1, t.fullFeature5, t.fullFeature2, t.fullFeature3, t.fullFeature4])
                ListTile(
                  leading: const Icon(Icons.check_circle_rounded, color: RiseColors.green),
                  title: Text(line),
                ),
              const SizedBox(height: 12),
              FutureBuilder<String?>(
                future: _price,
                builder: (context, snap) {
                  final price = snap.data;
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (price == null) {
                    return Text(
                      t.fullUnavailable,
                      key: const ValueKey('unavailable'),
                      style: const TextStyle(color: RiseColors.muted),
                    );
                  }
                  return FilledButton(
                    key: const ValueKey('buy'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: _busy ? null : () => _run(_buy),
                    child: Text(t.fullBuy(price), style: const TextStyle(fontSize: 18)),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _busy ? null : () => _run(_restore),
                child: Text(t.fullRestore),
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 12),
              Semantics(liveRegion: true, child: Text(_message!, style: const TextStyle(fontSize: 16))),
            ],
          ],
        ),
      ),
    );
  }
}
