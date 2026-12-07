import 'dart:async';

import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

enum _Sync { ready, loading, offline, retrying, saved }

class RecoveryExample extends StatefulWidget {
  const RecoveryExample({super.key});
  @override
  State<RecoveryExample> createState() => _RecoveryExampleState();
}

class _RecoveryExampleState extends State<RecoveryExample> {
  final sync = ValueNotifier(_Sync.ready);
  Timer? timer;

  void refresh() {
    final retry = sync.value == _Sync.offline;
    sync.value = retry ? _Sync.retrying : _Sync.loading;
    timer?.cancel();
    timer = Timer(
      const Duration(milliseconds: 1150),
      () => sync.value = retry ? _Sync.saved : _Sync.offline,
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    sync.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: sync,
    builder: (context, state, _) => SoftAsyncContent<int>(
      data: state == _Sync.saved ? 14 : 12,
      isLoading: state == _Sync.loading || state == _Sync.retrying,
      error: state == _Sync.offline ? 'Connection lost' : null,
      progressBuilder: (_, _) =>
          const LinearProgressIndicator(semanticsLabel: 'Syncing tracks'),
      errorBuilder: (_, _, _) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Connection lost'),
          TextButton(onPressed: refresh, child: const Text('Retry')),
        ],
      ),
      contentBuilder: (context, tracks, feedback) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.offline_pin_outlined, size: 36),
          const SizedBox(height: 10),
          Text(
            '$tracks saved tracks',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: Center(
              child:
                  feedback ??
                  (state == _Sync.ready || state == _Sync.saved
                      ? FilledButton.tonal(
                          onPressed: refresh,
                          child: Text(
                            state == _Sync.saved
                                ? 'Sync again'
                                : 'Sync library',
                          ),
                        )
                      : const SizedBox.shrink()),
            ),
          ),
        ],
      ),
    ),
  );
}
