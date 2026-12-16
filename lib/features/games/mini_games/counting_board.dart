import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_fonts.dart';
import '../../../core/audio_service.dart';
import '../../../core/growth/persian_digits.dart';

/// Touching an object numbers it exactly once, in the child's chosen order.
class CountingBoard extends StatefulWidget {
  final List<String> objects;
  const CountingBoard({super.key, required this.objects});

  @override
  State<CountingBoard> createState() => _CountingBoardState();
}

class _CountingBoardState extends State<CountingBoard> {
  final _order = <int, int>{};

  void _count(int index) {
    if (_order.containsKey(index)) return;
    setState(() => _order[index] = _order.length + 1);
    HapticFeedback.selectionClick();
    AudioService.select();
  }

  @override
  Widget build(BuildContext context) {
    final quiet = MediaQuery.disableAnimationsOf(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x26002F50), offset: Offset(0, 5), blurRadius: 12)
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (MediaQuery.sizeOf(context).height >= 700)
          Image.asset(
            _order.length == widget.objects.length
                ? 'assets/mascot/fandoghi_celebrate_v2.webp'
                : 'assets/mascot/fandoghi_wave_v2.webp',
            height: 96,
            cacheWidth: 288,
            excludeFromSemantics: true,
          ),
        Semantics(
            liveRegion: true,
            child: Text(
              _order.isEmpty
                  ? 'هر کدام را یک بار لمس کن'
                  : _order.length == widget.objects.length
                      ? 'همه را شمردی! عددش را پیدا کن'
                      : 'تا اینجا ${PersianDigits.toFa(_order.length)} تا شمردی',
              style: AppFonts.vazirmatn(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF17554B)),
              textAlign: TextAlign.center,
            )),
        const SizedBox(height: 8),
        Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 6,
            spacing: 6,
            children: [
              for (var i = 0; i < widget.objects.length; i++)
                Semantics(
                  button: true,
                  selected: _order.containsKey(i),
                  label: _order[i] == null
                      ? widget.objects[i]
                      : 'شمارهٔ ${PersianDigits.toFa(_order[i]!)}',
                  child: GestureDetector(
                    key: ValueKey('count-$i'),
                    onTap: () => _count(i),
                    child: AnimatedContainer(
                      width: 48,
                      height: 48,
                      duration: quiet
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: _order.containsKey(i)
                            ? const Color(0xFFB7F3D9)
                            : Colors.white,
                        border: Border.all(
                            width: 1.5,
                            color: _order.containsKey(i)
                                ? const Color(0xFF15805E)
                                : const Color(0xFFEACD96)),
                      ),
                      child: Stack(alignment: Alignment.center, children: [
                        Text(widget.objects[i],
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(fontSize: 26)),
                        if (_order.containsKey(i))
                          Align(
                              alignment: Alignment.bottomRight,
                              child: CircleAvatar(
                                radius: 10,
                                backgroundColor: const Color(0xFF105C50),
                                child: Text(PersianDigits.toFa(_order[i]!),
                                    textScaler: TextScaler.noScaling,
                                    style: AppFonts.vazirmatn(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                              )),
                      ]),
                    ),
                  ),
                ),
            ]),
      ]),
    );
  }
}
