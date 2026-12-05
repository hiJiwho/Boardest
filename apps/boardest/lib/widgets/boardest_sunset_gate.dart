import 'package:flutter/material.dart';

/// Boardest Sunset Gate:
/// - Until 2026-12-31 23:59:59 KST: allows full normal operation with a top notice banner.
/// - From  2027-01-01 00:00:00 KST: blocks legacy Boardest app access and directs users
///   to https://bdo.web.app/bst-end and https://bodock.web.app.
class BoardestSunsetGate extends StatefulWidget {
  const BoardestSunsetGate({super.key, required this.child});

  final Widget child;

  /// Hard cutoff: 2027-01-01 00:00:00 KST (2026-12-31 15:00:00 UTC)
  static final DateTime blockCutoffUtc = DateTime.utc(2026, 12, 31, 15, 0, 0);

  static bool get isBlockedNow => DateTime.now().toUtc().isAfter(blockCutoffUtc);

  @override
  State<BoardestSunsetGate> createState() => _BoardestSunsetGateState();
}

class _BoardestSunsetGateState extends State<BoardestSunsetGate> {
  bool _bannerDismissed = false;

  @override
  Widget build(BuildContext context) {
    if (BoardestSunsetGate.isBlockedNow) {
      return Scaffold(
        backgroundColor: const Color(0xFF0B0F19),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.campaign_rounded,
                      size: 64, color: Color(0xFF00F5D4)),
                  const SizedBox(height: 20),
                  const Text(
                    'Boardest 서비스가 종료되었습니다',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '보데스트 서비스는 2026년 12월 31일자로 종료되었으며,\n'
                    '2027년 3월 1일부터 차세대 플랫폼 Bo-dock으로 새롭게 찾아옵니다.\n\n'
                    '기존 Google Drive(bst-save · bst-pen)와 학교 데이터는 안전하게 유지됩니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9CA3AF), height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF00F5D4)),
                    ),
                    child: const SelectableText(
                      '자세한 안내 및 Bo-dock 마이그레이션:\nhttps://bdo.web.app/bst-end',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF00F5D4),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Until 2026-12-31 23:59:59 KST: full compatibility + gentle sunset notice banner
    return Column(
      children: [
        if (!_bannerDismissed)
          Material(
            color: const Color(0xFF1E293B),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Color(0xFFFCD34D), size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '보데스트 서비스는 2026.12.31 종료되며 2027.03.01 Bo-dock으로 전환됩니다. (안내: bdo.web.app/bst-end)',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close,
                          color: Colors.white54, size: 16),
                      onPressed: () => setState(() => _bannerDismissed = true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
