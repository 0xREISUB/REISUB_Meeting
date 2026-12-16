import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The LiveKit data topic that drawings on a shared screen travel on.
const annotationTopic = 'reisub.annotation';

/// One line drawn on a shared screen. Points are fractions of the shared
/// picture's width and height, so they land on the same spot at any size.
class AnnotationStroke {
  AnnotationStroke({
    required this.id,
    required this.author,
    required this.color,
    required this.width,
    List<Offset>? points,
  }) : points = points ?? [];

  final String id;

  /// The identity of whoever drew it.
  final String author;
  final Color color;

  /// Line width as a fraction of the picture's width.
  final double width;
  final List<Offset> points;
}

/// What a pointer does on the shared screen.
enum AnnotationTool { none, pen, eraser }

/// Pen colours offered to everyone.
const annotationColors = [
  Color(0xFFFF3B30),
  Color(0xFFFFCC00),
  Color(0xFF34C759),
  Color(0xFF0A84FF),
  Color(0xFFBF5AF2),
  Color(0xFFFFFFFF),
];

/// Line widths offered, as fractions of the picture's width.
const annotationWidths = [0.0025, 0.005, 0.01];

/// The drawings on the current shared screen and who may add to them.
///
/// Every device keeps its own board and applies the same rules to its own
/// drawing and to what arrives: the person sharing may always draw, and
/// others only while the sharer allows it. Nothing on the server checks
/// this, so a modified app could ignore it.
class AnnotationBoard {
  String? _sharer;
  bool viewersMayDraw = false;

  /// Whether the sharer's screen itself shows the drawings, so the shared
  /// picture carries them (Linux, where the drawing window is captured too).
  /// Viewers then paint none of their own over it.
  bool inPicture = false;
  final _strokes = <String, AnnotationStroke>{};

  /// The identity of the person sharing their screen, or null.
  String? get sharer => _sharer;

  /// The drawings, oldest first.
  Iterable<AnnotationStroke> get strokes => _strokes.values;

  AnnotationStroke? stroke(String id) => _strokes[id];

  bool mayDraw(String identity) =>
      _sharer != null &&
      identity.isNotEmpty &&
      (identity == _sharer || viewersMayDraw);

  /// Whether [identity] may remove [stroke]: their own, or any for the sharer.
  bool mayErase(String identity, AnnotationStroke stroke) =>
      stroke.author == identity || (identity.isNotEmpty && identity == _sharer);

  /// A new share starts with an empty board; so does the end of one.
  void setSharer(String? identity) {
    if (identity == _sharer) return;
    _sharer = identity;
    viewersMayDraw = false;
    inPicture = false;
    _strokes.clear();
  }

  /// Applies [message] from [sender]; returns whether the rules allowed it.
  bool apply(String sender, Map<String, Object?> message) {
    if (_sharer == null || sender.isEmpty) return false;
    final id = message['id'];
    switch (message['t']) {
      case 'open':
        if (sender != _sharer) return false;
        viewersMayDraw = message['v'] == true;
        return true;
      case 'picture':
        if (sender != _sharer) return false;
        inPicture = message['v'] == true;
        return true;
      case 'begin':
        if (id is! String || !mayDraw(sender) || _strokes.containsKey(id)) {
          return false;
        }
        final stroke = _newStroke(id, sender, message);
        if (stroke == null) return false;
        _strokes[id] = stroke;
        return true;
      case 'stroke':
        // The sharer passes on every drawing to someone who joins later.
        final author = message['a'];
        if (sender != _sharer || id is! String || author is! String) {
          return false;
        }
        final stroke = _newStroke(id, author, message);
        if (stroke == null) return false;
        _strokes[id] = stroke;
        return true;
      case 'points':
        final stroke = _strokes[id];
        if (stroke == null || (stroke.author != sender && sender != _sharer)) {
          return false;
        }
        stroke.points.addAll(_points(message['p']));
        return true;
      case 'erase':
        final stroke = _strokes[id];
        if (stroke == null || !mayErase(sender, stroke)) return false;
        _strokes.remove(id);
        return true;
      case 'clear':
        if (message['all'] == true) {
          if (sender != _sharer) return false;
          _strokes.clear();
        } else {
          _strokes.removeWhere((_, stroke) => stroke.author == sender);
        }
        return true;
    }
    return false;
  }

  static AnnotationStroke? _newStroke(
    String id,
    String author,
    Map<String, Object?> message,
  ) {
    final color = message['c'];
    final width = message['w'];
    if (color is! int || width is! num) return null;
    return AnnotationStroke(
      id: id,
      author: author,
      color: Color(color),
      width: width.toDouble().clamp(0.0005, 0.05),
      points: _points(message['p']),
    );
  }

  static List<Offset> _points(Object? flat) {
    if (flat is! List) return [];
    final points = <Offset>[];
    for (var i = 0; i + 1 < flat.length; i += 2) {
      final x = flat[i];
      final y = flat[i + 1];
      if (x is num && y is num) {
        points.add(
          Offset(x.toDouble().clamp(0.0, 1.0), y.toDouble().clamp(0.0, 1.0)),
        );
      }
    }
    return points;
  }

  /// Points as a flat list rounded to four places, to keep packets small.
  static List<double> flatten(Iterable<Offset> points) => [
    for (final point in points) ...[_round(point.dx), _round(point.dy)],
  ];

  static double _round(double value) => (value * 10000).round() / 10000;
}

List<int> encodeAnnotation(Map<String, Object?> message) =>
    utf8.encode(jsonEncode(message));

Map<String, Object?>? decodeAnnotation(List<int> data) {
  try {
    final value = jsonDecode(utf8.decode(data));
    return value is Map<String, Object?> ? value : null;
  } catch (_) {
    return null;
  }
}

/// Sends [message] to everyone, or only to [to].
typedef AnnotationSender = void Function(
  Map<String, Object?> message, {
  List<String>? to,
});

/// This device's drawing: its pen, what it sends and what it receives.
class AnnotationController extends ChangeNotifier {
  AnnotationController({
    required this.send,
    required this.localIdentity,
    this.allowViewers,
    this.mayPublish,
  });

  /// How often points of a line being drawn are sent.
  static const flushEvery = Duration(milliseconds: 40);

  /// The most points in one packet; LiveKit keeps reliable packets small.
  static const pointsPerPacket = 400;

  final AnnotationSender send;
  final String Function() localIdentity;

  /// Asks the server to let the others draw, or to stop them; false when it
  /// would not. Null: nothing to ask.
  final Future<bool> Function(bool open)? allowViewers;

  /// Whether the server lets this device send drawings now; null: always.
  final bool Function()? mayPublish;
  final board = AnnotationBoard();

  /// Packets from someone not yet known as the sharer: the sharer sends
  /// what is drawn the moment someone joins, perhaps before that device
  /// has learnt who shares. Kept until it has.
  final _early = <(DateTime, String, Map<String, Object?>)>[];
  static const _earlyLimit = 4000;

  AnnotationTool _tool = AnnotationTool.none;
  int colorIndex = 0;
  int widthIndex = 1;

  final _idPrefix = math.Random().nextInt(1 << 30).toRadixString(36);
  int _nextId = 0;
  String? _drawing;
  final _unsent = <Offset>[];
  Timer? _flushTimer;
  bool _disposed = false;

  AnnotationTool get tool => canDraw ? _tool : AnnotationTool.none;
  Color get color => annotationColors[colorIndex];

  /// Whether this device may draw on the screen being shared now: the
  /// sharer's rules, and the server's for the others.
  bool get canDraw =>
      board.mayDraw(localIdentity()) &&
      (isSharer || (mayPublish?.call() ?? true));

  /// Whether this device is the one sharing its screen.
  bool get isSharer {
    final sharer = board.sharer;
    return sharer != null && sharer == localIdentity();
  }

  bool get hasStrokes => board.strokes.isNotEmpty;

  bool get hasOwnStrokes {
    final me = localIdentity();
    return board.strokes.any((stroke) => stroke.author == me);
  }

  void setTool(AnnotationTool tool) {
    if (_tool == tool) return;
    end();
    _tool = tool;
    _changed();
  }

  void setColor(int index) {
    colorIndex = index.clamp(0, annotationColors.length - 1);
    if (_tool != AnnotationTool.pen) _tool = AnnotationTool.pen;
    _changed();
  }

  void setWidth(int index) {
    widthIndex = index.clamp(0, annotationWidths.length - 1);
    _changed();
  }

  /// Follows who shares their screen; a new share starts with no drawings.
  void setSharer(String? identity) {
    if (identity == board.sharer) return;
    _cancelDrawing();
    board.setSharer(identity);
    _tool = AnnotationTool.none;
    final early = List.of(_early);
    _early.clear();
    final since = DateTime.now().subtract(const Duration(seconds: 15));
    for (final (at, sender, message) in early) {
      if (sender == identity && at.isAfter(since)) board.apply(sender, message);
    }
    // Asks the sharer for what is already drawn.
    if (identity != null && identity != localIdentity()) {
      send(const {'t': 'sync'}, to: [identity]);
    }
    _changed();
  }

  /// Starts a line at [point], given as fractions of the picture.
  void begin(Offset point) {
    if (tool != AnnotationTool.pen) return;
    end();
    final id = '$_idPrefix${_nextId++}';
    final message = <String, Object?>{
      't': 'begin',
      'id': id,
      'c': color.toARGB32(),
      'w': annotationWidths[widthIndex],
      'p': AnnotationBoard.flatten([point]),
    };
    if (!board.apply(localIdentity(), message)) return;
    _drawing = id;
    send(message);
    _changed();
  }

  void extend(Offset point) {
    final id = _drawing;
    if (id == null) return;
    final stroke = board.stroke(id);
    if (stroke == null) {
      _drawing = null;
      return;
    }
    stroke.points.add(point);
    _unsent.add(point);
    if (_unsent.length >= pointsPerPacket) {
      _flush();
    } else {
      _flushTimer ??= Timer(flushEvery, _flush);
    }
    _changed();
  }

  /// Finishes the line being drawn, if any.
  void end() {
    final id = _drawing;
    if (id == null) return;
    _flush();
    _drawing = null;
    send({'t': 'end', 'id': id});
  }

  void _flush() {
    _flushTimer?.cancel();
    _flushTimer = null;
    final id = _drawing;
    if (id == null || _unsent.isEmpty) return;
    send({'t': 'points', 'id': id, 'p': AnnotationBoard.flatten(_unsent)});
    _unsent.clear();
  }

  void _cancelDrawing() {
    _flushTimer?.cancel();
    _flushTimer = null;
    _unsent.clear();
    _drawing = null;
  }

  /// Removes the newest line near [point] that this device may remove.
  /// [size] is the picture's size on screen, so the reach is in pixels.
  void eraseAt(Offset point, Size size, {double reach = 14}) {
    if (tool != AnnotationTool.eraser || size.isEmpty) return;
    final me = localIdentity();
    final target = Offset(point.dx * size.width, point.dy * size.height);
    for (final stroke in board.strokes.toList().reversed) {
      if (!board.mayErase(me, stroke)) continue;
      final near = stroke.points.any((p) {
        final at = Offset(p.dx * size.width, p.dy * size.height);
        return (at - target).distance <= reach + stroke.width * size.width / 2;
      });
      if (!near) continue;
      final message = {'t': 'erase', 'id': stroke.id};
      if (board.apply(me, message)) {
        send(message);
        _changed();
      }
      return;
    }
  }

  /// Removes this device's drawings, or everyone's when the sharer asks.
  void clear({bool everyone = false}) {
    end();
    final message = {'t': 'clear', 'all': everyone};
    if (!board.apply(localIdentity(), message)) return;
    send(message);
    _changed();
  }

  bool _askingServer = false;

  /// The sharer lets the others draw, or stops them: the server first, as
  /// it decides who may send drawings; false when it would not.
  Future<bool> setViewersMayDraw(bool value) async {
    if (!isSharer || _askingServer) return false;
    final ask = allowViewers;
    if (ask != null) {
      _askingServer = true;
      try {
        if (!await ask(value)) return false;
      } finally {
        _askingServer = false;
      }
      if (_disposed || !isSharer) return false;
    }
    final message = {'t': 'open', 'v': value};
    if (!board.apply(localIdentity(), message)) return false;
    send(message);
    _changed();
    return true;
  }

  /// The server changed what this device may send.
  void permissionsChanged() {
    if (!canDraw) _cancelDrawing();
    _changed();
  }

  /// The sharer tells whether the shared picture shows the drawings.
  void setInPicture(bool value) {
    if (!isSharer || board.inPicture == value) return;
    final message = {'t': 'picture', 'v': value};
    if (!board.apply(localIdentity(), message)) return;
    send(message);
    _changed();
  }

  /// Whether this device paints the drawings: not over a picture that
  /// already shows them.
  bool get paintsStrokes => isSharer || !board.inPicture;

  /// Applies a packet that [sender] sent on [annotationTopic].
  void receive(String sender, List<int> data) {
    final message = decodeAnnotation(data);
    if (message == null) return;
    if (message['t'] == 'sync') {
      if (isSharer) sendStateTo(sender);
      return;
    }
    if (board.sharer == null) {
      if (_early.length < _earlyLimit) {
        _early.add((DateTime.now(), sender, message));
      }
      return;
    }
    final wasAllowed = canDraw;
    if (!board.apply(sender, message)) return;
    if (wasAllowed && !canDraw) _cancelDrawing();
    _changed();
  }

  /// The sharer sends what is drawn so far to someone who just came.
  void sendStateTo(String identity) {
    if (!isSharer) return;
    final to = [identity];
    send({'t': 'open', 'v': board.viewersMayDraw}, to: to);
    if (board.inPicture) send({'t': 'picture', 'v': true}, to: to);
    for (final stroke in board.strokes) {
      final points = stroke.points;
      final first = points.take(pointsPerPacket);
      send({
        't': 'stroke',
        'id': stroke.id,
        'a': stroke.author,
        'c': stroke.color.toARGB32(),
        'w': stroke.width,
        'p': AnnotationBoard.flatten(first),
      }, to: to);
      for (var i = pointsPerPacket; i < points.length; i += pointsPerPacket) {
        send({
          't': 'points',
          'id': stroke.id,
          'p': AnnotationBoard.flatten(points.skip(i).take(pointsPerPacket)),
        }, to: to);
      }
    }
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelDrawing();
    super.dispose();
  }
}
