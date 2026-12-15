import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/meeting/annotation/annotation_board.dart';
import 'package:v_meeting/meeting/widgets/meeting_tap_listener.dart';

/// The drawings over a shared picture, and the pen or eraser on it.
///
/// It must cover exactly the shared picture: points are fractions of its
/// size. While the pen or eraser is in hand it takes the pointer, so the
/// picture can neither be panned nor counted as tapped.
class AnnotationLayer extends StatefulWidget {
  const AnnotationLayer({super.key, required this.controller});

  final AnnotationController controller;

  @override
  State<AnnotationLayer> createState() => _AnnotationLayerState();
}

class _AnnotationLayerState extends State<AnnotationLayer> {
  int? _pointer;
  Size _size = Size.zero;

  AnnotationController get _controller => widget.controller;

  Offset _fraction(Offset local) => Offset(
    _size.width <= 0 ? 0 : (local.dx / _size.width).clamp(0.0, 1.0),
    _size.height <= 0 ? 0 : (local.dy / _size.height).clamp(0.0, 1.0),
  );

  void _down(PointerDownEvent event) {
    final tool = _controller.tool;
    if (tool == AnnotationTool.none || _pointer != null) return;
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    MeetingTapListener.ignorePointer(context, event.pointer);
    _pointer = event.pointer;
    final point = _fraction(event.localPosition);
    if (tool == AnnotationTool.pen) {
      _controller.begin(point);
    } else {
      _controller.eraseAt(point, _size);
    }
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final point = _fraction(event.localPosition);
    if (_controller.tool == AnnotationTool.pen) {
      _controller.extend(point);
    } else {
      _controller.eraseAt(point, _size);
    }
  }

  void _up(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _controller.end();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        return ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final tool = _controller.tool;
            final painting = CustomPaint(
              key: const ValueKey('annotation-layer'),
              size: Size.infinite,
              painter: AnnotationPainter(
                _controller.paintsStrokes
                    ? _controller.board.strokes.toList(growable: false)
                    : const [],
              ),
            );
            if (tool == AnnotationTool.none) {
              return IgnorePointer(child: painting);
            }
            return MouseRegion(
              cursor: tool == AnnotationTool.pen
                  ? SystemMouseCursors.precise
                  : SystemMouseCursors.click,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _down,
                onPointerMove: _move,
                onPointerUp: _up,
                onPointerCancel: _up,
                // Swallows the drags and pinches that would pan the picture or
                // turn the page underneath.
                child: RawGestureDetector(
                  behavior: HitTestBehavior.opaque,
                  gestures: {
                    _EagerPanRecognizer:
                        GestureRecognizerFactoryWithHandlers<
                          _EagerPanRecognizer
                        >(_EagerPanRecognizer.new, (_) {}),
                  },
                  child: painting,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Wins every drag at once, so nothing under the pen scrolls or zooms.
class _EagerPanRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Paints [strokes], whose points are fractions of the canvas size.
class AnnotationPainter extends CustomPainter {
  AnnotationPainter(this.strokes)
    : _pointCount = strokes.fold(0, (sum, s) => sum + s.points.length);

  final List<AnnotationStroke> strokes;

  // Lines grow in place, so the count of points tells whether to repaint.
  final int _pointCount;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final width = (stroke.width * size.width).clamp(1.5, 40.0);
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..isAntiAlias = true;
      Offset at(Offset p) => Offset(p.dx * size.width, p.dy * size.height);
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          at(stroke.points.first),
          width / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }
      final first = at(stroke.points.first);
      final path = Path()..moveTo(first.dx, first.dy);
      for (final point in stroke.points.skip(1)) {
        final next = at(point);
        path.lineTo(next.dx, next.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(AnnotationPainter oldDelegate) =>
      oldDelegate._pointCount != _pointCount ||
      oldDelegate.strokes.length != strokes.length ||
      !_sameStrokes(oldDelegate.strokes);

  bool _sameStrokes(List<AnnotationStroke> other) {
    for (var i = 0; i < strokes.length; i++) {
      if (!identical(strokes[i], other[i])) return false;
    }
    return true;
  }
}

/// Places [child] over the part of its box that a [videoSize] picture fills
/// when fitted whole into it, as a shared screen is shown.
class FittedPictureArea extends StatelessWidget {
  const FittedPictureArea({
    super.key,
    required this.videoSize,
    required this.child,
  });

  final Size videoSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        if (videoSize.isEmpty || box.isEmpty || !box.isFinite) {
          return const SizedBox.shrink();
        }
        final fitted = applyBoxFit(BoxFit.contain, videoSize, box).destination;
        final rect = Alignment.center.inscribe(fitted, Offset.zero & box);
        return Stack(
          children: [Positioned.fromRect(rect: rect, child: child)],
        );
      },
    );
  }
}
