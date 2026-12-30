import 'dart:async';

import 'package:dio/dio.dart';
import 'package:longyunvpn/common/common.dart';
import 'package:flutter/material.dart';

/// Download progress for the in-app updater.
///
/// Replaces the indeterminate "please wait" spinner the installer download used
/// to show: for a ~40 MB file that gave no indication of progress and no way
/// out. This reports percent and megabytes, and lets the user cancel.
class UpdateProgressDialog extends StatefulWidget {
  /// Download URL of the installer asset.
  final String url;

  /// Where the installer is written.
  final String savePath;

  /// Cancels the underlying request when the user backs out.
  final CancelToken cancelToken;

  const UpdateProgressDialog({
    super.key,
    required this.url,
    required this.savePath,
    required this.cancelToken,
  });

  @override
  State<UpdateProgressDialog> createState() => _UpdateProgressDialogState();
}

class _UpdateProgressDialogState extends State<UpdateProgressDialog> {
  int _received = 0;
  int _total = 0;
  bool _done = false;
  bool _cancelling = false;
  Timer? _cancelFallbackTimer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _cancelFallbackTimer?.cancel();
    if (!_done && !widget.cancelToken.isCancelled) {
      widget.cancelToken.cancel();
    }
    super.dispose();
  }

  Future<void> _start() async {
    final ok = await request.downloadFile(
      widget.url,
      widget.savePath,
      cancelToken: widget.cancelToken,
      onProgress: (received, total) {
        if (!mounted || _done) return;
        setState(() {
          _received = received;
          _total = total;
        });
      },
    );
    _done = true;
    _cancelFallbackTimer?.cancel();
    if (mounted) {
      Navigator.of(
        context,
      ).pop(ok && !_cancelling && !widget.cancelToken.isCancelled);
    }
  }

  void _onCancel() {
    if (_cancelling || _done) return;
    setState(() => _cancelling = true);
    widget.cancelToken.cancel();
    // Wait briefly for downloadFile to close the file handle before popping;
    // fall back to popping after 3s if the underlying stream stalls.
    _cancelFallbackTimer = Timer(const Duration(seconds: 3), () {
      if (_done || !mounted) return;
      _done = true;
      Navigator.of(context).pop(false);
    });
  }

  static String _mb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    // total is -1 until the server reports Content-Length; show an
    // indeterminate bar until then rather than a bogus 0%.
    final known = _total > 0;
    final fraction = known ? (_received / _total).clamp(0.0, 1.0) : null;
    return PopScope(
      // Only the Cancel button ends this, so the download can't be orphaned by
      // a stray back gesture while the file is still being written.
      canPop: false,
      child: AlertDialog(
        title: Text(l.downloadingUpdate),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: fraction),
            const SizedBox(height: 12),
            Text(
              known
                  ? '${_mb(_received)} / ${_mb(_total)}  ·  '
                        '${((fraction ?? 0) * 100).toStringAsFixed(0)}%'
                  : _mb(_received),
              style: context.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _cancelling ? null : _onCancel,
            child: Text(l.cancel),
          ),
        ],
      ),
    );
  }
}
