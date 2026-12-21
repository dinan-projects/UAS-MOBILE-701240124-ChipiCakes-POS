import 'package:flutter/material.dart';

class KartuInteraktifChipi extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const KartuInteraktifChipi({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
  });

  @override
  State<KartuInteraktifChipi> createState() => _KartuInteraktifChipiState();
}

class _KartuInteraktifChipiState extends State<KartuInteraktifChipi> {
  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _ditekan ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onHighlightChanged: (aktif) {
            if (_ditekan != aktif) {
              setState(() => _ditekan = aktif);
            }
          },
          child: widget.child,
        ),
      ),
    );
  }
}
