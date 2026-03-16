// lib/widgets/common/pinch_zoom_image.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// A network image that supports pinch-to-zoom via an [OverlayEntry].
///
/// Gesture design:
/// - [Listener] tracks raw pointer counts — guaranteed cleanup even when the
///   parent scroll view steals the gesture and cancels [onScaleEnd].
/// - Overlay is only inserted when scale > 1.05, so single-finger drags
///   (reported by Flutter as scale == 1.0) never spawn a phantom overlay.
/// - [onPinchStart] / [onPinchEnd] let the parent [PageView] freeze its
///   scroll physics while a pinch is active.
class PinchZoomImage extends StatefulWidget {
  final String imageUrl;
  final double aspectRatio;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onPinchStart;
  final VoidCallback? onPinchEnd;

  const PinchZoomImage({
    super.key,
    required this.imageUrl,
    this.aspectRatio = 1.0,
    this.onDoubleTap,
    this.onPinchStart,
    this.onPinchEnd,
  });

  @override
  State<PinchZoomImage> createState() => _PinchZoomImageState();
}

class _PinchZoomImageState extends State<PinchZoomImage> {
  OverlayEntry? _overlayEntry;
  int _activePointers = 0;
  bool _overlayVisible = false;
  double _activeScale = 1.0;
  Offset _activeFocal = Offset.zero;

  // ── Raw pointer tracking (safety net) ─────────────────────────────────────

  void _onPointerDown(PointerDownEvent _) => _activePointers++;

  void _onPointerUp(PointerUpEvent _) {
    _activePointers--;
    if (_activePointers <= 0) { _activePointers = 0; _triggerClose(); }
  }

  void _onPointerCancel(PointerCancelEvent _) {
    _activePointers--;
    if (_activePointers <= 0) { _activePointers = 0; _triggerClose(); }
  }

  // ── Scale gesture ──────────────────────────────────────────────────────────

  void _onScaleStart(ScaleStartDetails d) {
    _activeScale = 1.0;
    _activeFocal = d.focalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final newScale = d.scale.clamp(1.0, 5.0);
    _activeFocal = d.focalPoint;
    if (newScale > 1.05 && !_overlayVisible) _showOverlay();
    _activeScale = newScale;
    _overlayEntry?.markNeedsBuild();
  }

  void _onScaleEnd(ScaleEndDetails _) => _triggerClose();

  // ── Overlay lifecycle ──────────────────────────────────────────────────────

  void _showOverlay() {
    if (_overlayVisible) return;
    _overlayVisible = true;
    widget.onPinchStart?.call();

    final box = context.findRenderObject() as RenderBox;
    final origin = box.localToGlobal(Offset.zero);
    final size = box.size;

    _overlayEntry = OverlayEntry(
      builder: (_) => _ZoomOverlay(
        imageUrl: widget.imageUrl,
        origin: origin,
        size: size,
        getScale: () => _activeScale,
        getFocal: () => _activeFocal,
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  /// Idempotent — safe to call from both [_onScaleEnd] and the [Listener].
  void _triggerClose() {
    if (!_overlayVisible) return;
    _overlayVisible = false;
    widget.onPinchEnd?.call();
    _overlayEntry?.remove();
    _overlayEntry = null;

    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox;

    _overlayEntry = OverlayEntry(
      builder: (_) => _SpringBackOverlay(
        imageUrl: widget.imageUrl,
        origin: box.localToGlobal(Offset.zero),
        size: box.size,
        onDone: _removeOverlay,
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: widget.onDoubleTap,
        onScaleStart: _onScaleStart,
        onScaleUpdate: _onScaleUpdate,
        onScaleEnd: _onScaleEnd,
        child: AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: CachedNetworkImage(
            imageUrl: widget.imageUrl,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: const Color(0xFFEBEBF4)),
            errorWidget: (_, __, ___) => Container(
              color: const Color(0xFFEBEBF4),
              child: const Icon(Icons.broken_image_outlined, size: 40, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Live overlay — rebuilt on every markNeedsBuild() call during the gesture
// ─────────────────────────────────────────────────────────────────────────────

class _ZoomOverlay extends StatelessWidget {
  final String imageUrl;
  final Offset origin;
  final Size size;
  final double Function() getScale;
  final Offset Function() getFocal;

  const _ZoomOverlay({
    required this.imageUrl,
    required this.origin,
    required this.size,
    required this.getScale,
    required this.getFocal,
  });

  @override
  Widget build(BuildContext context) {
    final scale = getScale();
    final focal = getFocal();
    final cx = origin.dx + size.width / 2;
    final cy = origin.dy + size.height / 2;
    final tx = (focal.dx - cx) * (scale - 1) * 0.08;
    final ty = (focal.dy - cy) * (scale - 1) * 0.08;
    final dimOpacity = ((scale - 1) / 3).clamp(0.0, 0.55);

    return Stack(children: [
      Positioned.fill(
        child: IgnorePointer(
          child: Opacity(opacity: dimOpacity, child: const ColoredBox(color: Colors.black)),
        ),
      ),
      Positioned(
        left: origin.dx, top: origin.dy,
        width: size.width, height: size.height,
        child: IgnorePointer(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..translate(tx, ty)..scale(scale),
            child: CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover),
          ),
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Spring-back overlay — animates scale → 1.0 then removes itself
// ─────────────────────────────────────────────────────────────────────────────

class _SpringBackOverlay extends StatefulWidget {
  final String imageUrl;
  final Offset origin;
  final Size size;
  final VoidCallback onDone;

  const _SpringBackOverlay({
    required this.imageUrl,
    required this.origin,
    required this.size,
    required this.onDone,
  });

  @override
  State<_SpringBackOverlay> createState() => _SpringBackOverlayState();
}

class _SpringBackOverlayState extends State<_SpringBackOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _ctrl.forward(from: 0).then((_) { if (mounted) widget.onDone(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final scale = _scaleAnim.value;
        final dim = ((scale - 1) / 3).clamp(0.0, 0.55);
        return Stack(children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(opacity: dim, child: const ColoredBox(color: Colors.black)),
            ),
          ),
          Positioned(
            left: widget.origin.dx, top: widget.origin.dy,
            width: widget.size.width, height: widget.size.height,
            child: IgnorePointer(
              child: Transform.scale(
                scale: scale,
                child: CachedNetworkImage(imageUrl: widget.imageUrl, fit: BoxFit.cover),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
