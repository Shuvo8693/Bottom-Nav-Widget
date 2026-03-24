import 'package:flutter/material.dart';
import 'dart:ui';

// ─────────────────────────────────────────────
//  USAGE EXAMPLE — drop into your MaterialApp
// ─────────────────────────────────────────────
//
//  CustomBottomNavBar(
//    currentIndex: _currentIndex,
//    onTap: (i) => setState(() => _currentIndex = i),
//    items: const [
//      NavItem(icon: Icons.home_rounded,     label: 'Home'),
//      NavItem(icon: Icons.explore_rounded,  label: 'Explore'),
//      NavItem(icon: Icons.add_circle_outline_rounded, label: 'Create', isAccent: true),
//      NavItem(icon: Icons.notifications_rounded, label: 'Alerts'),
//      NavItem(icon: Icons.person_rounded,   label: 'Profile'),
//    ],
//  )
// ─────────────────────────────────────────────

// ══════════════════════════════════════════════
//  DATA MODEL
// ══════════════════════════════════════════════

class NavItem {
  final IconData icon;
  final String label;
  final bool isAccent; // floating accent pill (e.g. FAB-style center button)

  const NavItem({
    required this.icon,
    required this.label,
    this.isAccent = false,
  });
}

// ══════════════════════════════════════════════
//  CUSTOM BOTTOM NAV BAR
// ══════════════════════════════════════════════

class CustomBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;

  /// Theme customisation (all optional — sensible defaults provided)
  final Color? backgroundColor;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? accentColor;
  final double height;
  final double borderRadius;
  final bool showLabels;
  final Duration animationDuration;
  final Curve animationCurve;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.activeColor,
    this.inactiveColor,
    this.accentColor,
    this.height = 72,
    this.borderRadius = 28,
    this.showLabels = true,
    this.animationDuration = const Duration(milliseconds: 350),
    this.animationCurve = Curves.easeInOutCubicEmphasized,
  }) : assert(items.length >= 2 && items.length <= 5,
  'NavBar requires 2–5 items');

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar>
    with TickerProviderStateMixin {
  // ── per-item animation controllers ──────────────────────────────
  late final List<AnimationController> _iconControllers;
  late final List<Animation<double>> _iconScales;
  late final List<Animation<double>> _iconBounces;

  // ── sliding indicator ────────────────────────────────────────────
  late AnimationController _indicatorController;
  late Animation<double> _indicatorPosition;
  late Animation<double> _indicatorWidth;

  int _previousIndex = 0;

  // ── ripple splash pool ───────────────────────────────────────────
  final List<_SplashData> _splashes = [];

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;

    // Per-item icon controllers
    _iconControllers = List.generate(
      widget.items.length,
          (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 450),
      ),
    );
    _iconScales = _iconControllers.map((c) {
      return TweenSequence<double>([
        TweenSequenceItem(
            tween: Tween(begin: 1.0, end: 1.35)
                .chain(CurveTween(curve: Curves.easeOut)),
            weight: 40),
        TweenSequenceItem(
            tween: Tween(begin: 1.35, end: 0.9)
                .chain(CurveTween(curve: Curves.easeIn)),
            weight: 30),
        TweenSequenceItem(
            tween: Tween(begin: 0.9, end: 1.0)
                .chain(CurveTween(curve: Curves.elasticOut)),
            weight: 30),
      ]).animate(c);
    }).toList();
    _iconBounces = _iconControllers.map((c) {
      return TweenSequence<double>([
        TweenSequenceItem(
            tween: Tween(begin: 0.0, end: -6.0)
                .chain(CurveTween(curve: Curves.easeOut)),
            weight: 40),
        TweenSequenceItem(
            tween: Tween(begin: -6.0, end: 2.0)
                .chain(CurveTween(curve: Curves.easeIn)),
            weight: 30),
        TweenSequenceItem(
            tween: Tween(begin: 2.0, end: 0.0)
                .chain(CurveTween(curve: Curves.elasticOut)),
            weight: 30),
      ]).animate(c);
    }).toList();

    // Indicator controller
    _indicatorController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _indicatorPosition = Tween<double>(
      begin: widget.currentIndex.toDouble(),
      end: widget.currentIndex.toDouble(),
    ).animate(CurvedAnimation(
      parent: _indicatorController,
      curve: widget.animationCurve,
    ));
    _indicatorWidth = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.6), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.6, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(
      parent: _indicatorController,
      curve: Curves.easeInOutCubic,
    ));

    // Trigger initial icon animation
    _iconControllers[widget.currentIndex].forward();
  }

  @override
  void didUpdateWidget(CustomBottomNavBar old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _previousIndex = old.currentIndex;
      _animateToIndex(widget.currentIndex);
    }
  }

  void _animateToIndex(int index) {
    // Update sliding indicator
    _indicatorPosition = Tween<double>(
      begin: _previousIndex.toDouble(),
      end: index.toDouble(),
    ).animate(CurvedAnimation(
      parent: _indicatorController,
      curve: widget.animationCurve,
    ));
    _indicatorController
      ..reset()
      ..forward();

    // Bounce the new icon
    _iconControllers[index]
      ..reset()
      ..forward();
  }

  void _handleTap(int index, Offset localPosition) {
    // Spawn ripple
    final splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    final splash = _SplashData(
      index: index,
      offset: localPosition,
      controller: splashController,
    );
    setState(() => _splashes.add(splash));
    splashController.forward().then((_) {
      setState(() => _splashes.remove(splash));
      splashController.dispose();
    });

    widget.onTap(index);
  }

  @override
  void dispose() {
    for (final c in _iconControllers) {
      c.dispose();
    }
    _indicatorController.dispose();
    super.dispose();
  }

  // ── colours ──────────────────────────────────────────────────────

  Color get _bg =>
      widget.backgroundColor ?? const Color(0xFF0F0F14);
  Color get _active =>
      widget.activeColor ?? const Color(0xFFBFA8FF);
  Color get _inactive =>
      widget.inactiveColor ?? const Color(0xFF5A5A72);
  Color get _accent =>
      widget.accentColor ?? const Color(0xFF7B5CFF);

  // ── build ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: widget.height,
              decoration: BoxDecoration(
                color: _bg.withOpacity(0.92),
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: Border.all(
                  color: Colors.white.withOpacity(0.07),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 32,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: _accent.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _indicatorController,
                  ..._iconControllers,
                ]),
                builder: (context, _) {
                  return Stack(
                    children: [
                      // Sliding glowing indicator blob
                      _buildIndicator(context),

                      // Splash ripples
                      ..._splashes.map((s) => _buildSplash(s)),

                      // Nav items row
                      Row(
                        children: List.generate(widget.items.length, (i) {
                          return _buildItem(context, i);
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── sliding indicator ─────────────────────────────────────────────

  Widget _buildIndicator(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final itemWidth = constraints.maxWidth / widget.items.length;
      const dotWidth = 36.0;
      final stretchedWidth = dotWidth * _indicatorWidth.value;

      final x = _indicatorPosition.value * itemWidth +
          (itemWidth / 2) -
          stretchedWidth / 2;

      return Positioned(
        bottom: 6,
        left: x,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: 1.0,
          child: Container(
            width: stretchedWidth,
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: LinearGradient(
                colors: [
                  _active.withOpacity(0.3),
                  _active,
                  _active.withOpacity(0.3),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: _active.withOpacity(0.6),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ── splash ripple ─────────────────────────────────────────────────

  Widget _buildSplash(_SplashData s) {
    return LayoutBuilder(builder: (context, constraints) {
      final itemWidth = constraints.maxWidth / widget.items.length;
      final x = s.index * itemWidth;
      return Positioned(
        left: x,
        width: itemWidth,
        top: 0,
        bottom: 0,
        child: AnimatedBuilder(
          animation: s.controller,
          builder: (_, __) {
            final t = s.controller.value;
            final radius = t * 80.0;
            final opacity = (1.0 - t) * 0.25;
            return ClipRect(
              child: CustomPaint(
                painter: _RipplePainter(
                  color: _active.withOpacity(opacity),
                  radius: radius,
                  center: Offset(itemWidth / 2, widget.height / 2),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  // ── single nav item ───────────────────────────────────────────────

  Widget _buildItem(BuildContext context, int index) {
    final item = widget.items[index];
    final isSelected = widget.currentIndex == index;
    final color = isSelected ? _active : _inactive;

    return Expanded(
      child: GestureDetector(
        onTapDown: (d) => _handleTap(index, d.localPosition),
        behavior: HitTestBehavior.opaque,
        child: item.isAccent
            ? _buildAccentItem(index, isSelected)
            : _buildRegularItem(index, item, isSelected, color),
      ),
    );
  }

  Widget _buildRegularItem(
      int index, NavItem item, bool isSelected, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.translate(
          offset: Offset(0, _iconBounces[index].value),
          child: Transform.scale(
            scale: _iconScales[index].value,
            child: AnimatedContainer(
              duration: widget.animationDuration,
              curve: widget.animationCurve,
              width: isSelected ? 44 : 36,
              height: isSelected ? 44 : 36,
              decoration: isSelected
                  ? BoxDecoration(
                shape: BoxShape.circle,
                color: _active.withOpacity(0.12),
                boxShadow: [
                  BoxShadow(
                    color: _active.withOpacity(0.18),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              )
                  : null,
              child: Icon(
                item.icon,
                color: color,
                size: isSelected ? 22 : 20,
              ),
            ),
          ),
        ),
        if (widget.showLabels) ...[
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: widget.animationDuration,
            curve: widget.animationCurve,
            style: TextStyle(
              fontSize: isSelected ? 10.5 : 9.5,
              fontWeight:
              isSelected ? FontWeight.w700 : FontWeight.w500,
              color: color,
              letterSpacing: isSelected ? 0.3 : 0,
            ),
            child: Text(item.label),
          ),
        ],
      ],
    );
  }

  // Accent (FAB-style) item — e.g. a centre "Create" button
  Widget _buildAccentItem(int index, bool isSelected) {
    final item = widget.items[index];
    return Center(
      child: Transform.translate(
        offset: Offset(0, _iconBounces[index].value - 4),
        child: Transform.scale(
          scale: _iconScales[index].value,
          child: AnimatedContainer(
            duration: widget.animationDuration,
            curve: widget.animationCurve,
            width: isSelected ? 52 : 46,
            height: isSelected ? 52 : 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: isSelected
                    ? [_accent, _accent.withBlue(220)]
                    : [
                  _accent.withOpacity(0.7),
                  _accent.withBlue(200).withOpacity(0.7)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: _accent.withOpacity(isSelected ? 0.55 : 0.3),
                  blurRadius: isSelected ? 20 : 10,
                  spreadRadius: isSelected ? 2 : 0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              item.icon,
              color: Colors.white,
              size: isSelected ? 24 : 22,
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  RIPPLE PAINTER
// ══════════════════════════════════════════════

class _RipplePainter extends CustomPainter {
  final Color color;
  final double radius;
  final Offset center;

  _RipplePainter({
    required this.color,
    required this.radius,
    required this.center,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_RipplePainter old) =>
      old.radius != radius || old.color != color;
}

// ══════════════════════════════════════════════
//  INTERNAL SPLASH DATA
// ══════════════════════════════════════════════

class _SplashData {
  final int index;
  final Offset offset;
  final AnimationController controller;

  _SplashData({
    required this.index,
    required this.offset,
    required this.controller,
  });
}


class PageContent extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final Color color;

  const PageContent({
    super.key,
    required this.index,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.4,
          colors: [
            color.withOpacity(0.12),
            const Color(0xFF08080D),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.12),
                border: Border.all(color: color.withOpacity(0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 48),
            ),
            const SizedBox(height: 20),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tab ${index + 1} of 5',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}