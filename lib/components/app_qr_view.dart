import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AppQrView extends StatefulWidget {
  const AppQrView({
    super.key,
    required this.data,
    this.size = 200,
    this.expiresAt,
    this.onExpired,
  });

  final String data;
  final double size;
  final DateTime? expiresAt;
  final VoidCallback? onExpired;

  @override
  State<AppQrView> createState() => _AppQrViewState();
}

class _AppQrViewState extends State<AppQrView> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void didUpdateWidget(covariant AppQrView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) {
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    if (widget.expiresAt == null) return;
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemaining();
    });
  }

  void _updateRemaining() {
    final diff = widget.expiresAt!.difference(DateTime.now());
    if (diff.isNegative) {
      _timer?.cancel();
      if (mounted) {
        setState(() => _remaining = Duration.zero);
        widget.onExpired?.call();
      }
    } else if (mounted) {
      setState(() => _remaining = diff);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: QrImageView(
            data: widget.data,
            size: widget.size,
            backgroundColor: Colors.white,
          ),
        ),
        if (widget.expiresAt != null) ...[
          const SizedBox(height: 12),
          Text(
            'Expires in ${_remaining.inMinutes}:${(_remaining.inSeconds % 60).toString().padLeft(2, '0')}',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}
