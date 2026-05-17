import 'package:flutter/material.dart';

/// Carte cliquable avec effet de survol (scale + élévation).
/// Marche bien sur desktop/web ; sur mobile, simple tap.
class CarteSurvol extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final bool active;

  const CarteSurvol({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.active = true,
  });

  @override
  State<CarteSurvol> createState() => _EtatCarteSurvol();
}

class _EtatCarteSurvol extends State<CarteSurvol> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final actif = widget.active && widget.onTap != null;
    return MouseRegion(
      cursor: actif ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => actif ? setState(() => _hover = true) : null,
      onExit: (_) => actif ? setState(() => _hover = false) : null,
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hover ? 0.20 : 0.08),
                blurRadius: _hover ? 18 : 10,
                offset: Offset(0, _hover ? 8 : 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: widget.borderRadius,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: widget.borderRadius,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
