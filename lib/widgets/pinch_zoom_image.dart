// lib/widgets/pinch_zoom_image.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Wraps an image with a pinch-to-zoom overlay.
/// When the user pinches, the image scales over the entire screen via an
/// [OverlayEntry]. On pointer-up it animates back (elastic spring) and the
/// overlay is removed.
class PinchZoomImage extends StatefulWidget {
  final String imageUrl;
  final double aspectRatio;

  const PinchZoomImage({
    super.key,
    required this.imageUrl,
    this.aspectRatio = 1.0,
  });

  @override
  State<PinchZoomImage> createState() => _PinchZoomImageState();
}

class _PinchZoomImageState extends State<PinchZoomImage> {
  OverlayEntry? _overlayEntry;

  double _activeScale = 1.0;
  Offset _activeFocal = Offset.zero;
  Completer<void>? _endCompleter;

  void _onScaleStart(ScaleStartDetails details) {
    _activeScale = 1.0;
    _activeFocal = details.focalPoint;
    _endCompleter = Completer<void>();

    final renderBox = context.findRenderObject() as RenderBox;
    final origin = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (_) => _ZoomOverlay(
        imageUrl: widget.imageUrl,
        origin: origin,
        size: size,
        getScale: () => _activeScale,
        getFocal: () => _activeFocal,
        endSignal: _endCompleter!.future,
        onDone: _removeOverlay,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    _activeScale = details.scale.clamp(1.0, 5.0);
    _activeFocal = details.focalPoint;
    _overlayEntry?.markNeedsBuild();
  }

  void _onScaleEnd(ScaleEndDetails _) {
    _endCompleter?.complete();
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
    return GestureDetector(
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
            child: const Icon(Icons.broken_image_outlined,
                size: 40, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Overlay widget — floats above everything, handles spring-back animation
// ---------------------------------------------------------------------------

class _ZoomOverlay extends StatefulWidget {
  final String imageUrl;
  final Offset origin;
  final Size size;
  final double Function() getScale;
  final Offset Function() getFocal;
  final Future<void> endSignal;
  final VoidCallback onDone;

  const _ZoomOverlay({
    required this.imageUrl,
    required this.origin,
    required this.size,
    required this.getScale,
    required this.getFocal,
    required this.endSignal,
    required this.onDone,
  });

  @override
  State<_ZoomOverlay> createState() => _ZoomOverlayState();
}

class _ZoomOverlayState extends State<_ZoomOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _scaleAnim;
  bool _animatingBack = false;
  double _frozenScale = 1.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() => setState(() {}));

    widget.endSignal.then((_) {
      if (!mounted) return;
      _frozenScale = widget.getScale();
      _animatingBack = true;
      _scaleAnim = Tween<double>(begin: _frozenScale, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
      );
      _ctrl.forward(from: 0).then((_) => widget.onDone());
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = _animatingBack ? _scaleAnim.value : widget.getScale();
    final focal = widget.getFocal();
    final cx = widget.origin.dx + widget.size.width / 2;
    final cy = widget.origin.dy + widget.size.height / 2;
    final dimOpacity = ((scale - 1) / 3).clamp(0.0, 0.55);

    final tx = (focal.dx - cx) * (scale - 1) * 0.08;
    final ty = (focal.dy - cy) * (scale - 1) * 0.08;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: dimOpacity,
              child: const ColoredBox(color: Colors.black),
            ),
          ),
        ),
        Positioned(
          left: widget.origin.dx,
          top: widget.origin.dy,
          width: widget.size.width,
          height: widget.size.height,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translate(tx, ty)
              ..scale(scale),
            child: CachedNetworkImage(
              imageUrl: widget.imageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}