import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/meeting/annotation/annotation_board.dart';
import 'package:v_meeting/meeting/annotation/annotation_layer.dart';

/// A device's drawing whose packets are kept instead of sent.
class Device {
  Device(
    this.identity, {
    Future<bool> Function(bool open)? allowViewers,
    bool Function()? mayPublish,
  }) {
    controller = AnnotationController(
      send: (message, {to}) => sent.add((message, to)),
      localIdentity: () => identity,
      allowViewers: allowViewers,
      mayPublish: mayPublish,
    );
  }

  final String identity;
  late final AnnotationController controller;
  final sent = <(Map<String, Object?>, List<String>?)>[];

  List<String?> get kinds => [for (final (m, _) in sent) m['t'] as String?];

  /// Delivers everything sent so far to [other], as the data channel would.
  void deliverTo(Device other) {
    for (final (message, to) in sent) {
      if (to == null || to.contains(other.identity)) {
        other.controller.receive(identity, encodeAnnotation(message));
      }
    }
  }
}

Map<String, Object?> begin(String id, {List<double> p = const [0.1, 0.1]}) => {
  't': 'begin',
  'id': id,
  'c': 0xFFFF0000,
  'w': 0.005,
  'p': p,
};

void main() {
  group('AnnotationBoard', () {
    test('nobody draws while no one shares', () {
      final board = AnnotationBoard();
      expect(board.apply('sharer', begin('a')), isFalse);
      expect(board.strokes, isEmpty);
    });

    test('others draw only while the sharer allows it', () {
      final board = AnnotationBoard()..setSharer('sharer');
      expect(board.apply('viewer', begin('v1')), isFalse);
      expect(board.apply('sharer', begin('s1')), isTrue);
      expect(board.apply('viewer', {'t': 'open', 'v': true}), isFalse);
      expect(board.apply('sharer', {'t': 'open', 'v': true}), isTrue);
      expect(board.apply('viewer', begin('v1')), isTrue);
      expect(board.strokes.map((s) => s.id), ['s1', 'v1']);
    });

    test('a line grows only from whoever drew it, or the sharer', () {
      final board = AnnotationBoard()
        ..setSharer('sharer')
        ..viewersMayDraw = true;
      board.apply('viewer', begin('v1'));
      final points = {
        't': 'points',
        'id': 'v1',
        'p': [0.2, 0.2],
      };
      expect(board.apply('other', points), isFalse);
      expect(board.apply('viewer', points), isTrue);
      expect(board.stroke('v1')!.points, [
        const Offset(0.1, 0.1),
        const Offset(0.2, 0.2),
      ]);
    });

    test('everyone erases their own; the sharer erases any', () {
      final board = AnnotationBoard()
        ..setSharer('sharer')
        ..viewersMayDraw = true;
      board
        ..apply('sharer', begin('s1'))
        ..apply('viewer', begin('v1'))
        ..apply('viewer', begin('v2'));
      expect(board.apply('viewer', {'t': 'erase', 'id': 's1'}), isFalse);
      expect(board.apply('viewer', {'t': 'erase', 'id': 'v1'}), isTrue);
      expect(board.apply('sharer', {'t': 'erase', 'id': 'v2'}), isTrue);
      expect(board.strokes.map((s) => s.id), ['s1']);
    });

    test('only the sharer clears everyone', () {
      final board = AnnotationBoard()
        ..setSharer('sharer')
        ..viewersMayDraw = true;
      board
        ..apply('sharer', begin('s1'))
        ..apply('viewer', begin('v1'));
      expect(board.apply('viewer', {'t': 'clear', 'all': true}), isFalse);
      expect(board.apply('viewer', {'t': 'clear', 'all': false}), isTrue);
      expect(board.strokes.map((s) => s.id), ['s1']);
      expect(board.apply('sharer', {'t': 'clear', 'all': true}), isTrue);
      expect(board.strokes, isEmpty);
    });

    test('a new share starts empty and closed', () {
      final board = AnnotationBoard()
        ..setSharer('sharer')
        ..viewersMayDraw = true;
      board.apply('sharer', begin('s1'));
      board.setSharer('someone-else');
      expect(board.strokes, isEmpty);
      expect(board.viewersMayDraw, isFalse);
    });

    test('points stay on the picture and bad packets are ignored', () {
      final board = AnnotationBoard()..setSharer('sharer');
      expect(board.apply('sharer', begin('s1', p: [-1, 2, 0.5])), isTrue);
      expect(board.stroke('s1')!.points, [const Offset(0, 1)]);
      expect(board.apply('sharer', {'t': 'begin', 'id': 's2'}), isFalse);
      expect(decodeAnnotation([0xff, 0x00]), isNull);
    });
  });

  group('the server decides who may draw', () {
    test('the others draw only once the server lets them', () async {
      var serverSays = false;
      final asked = <bool>[];
      final sharer = Device(
        'sharer',
        allowViewers: (open) async {
          asked.add(open);
          return serverSays;
        },
      )..controller.setSharer('sharer');
      expect(await sharer.controller.setViewersMayDraw(true), isFalse);
      expect(sharer.controller.board.viewersMayDraw, isFalse);
      expect(sharer.kinds, isNot(contains('open')));

      serverSays = true;
      expect(await sharer.controller.setViewersMayDraw(true), isTrue);
      expect(asked, [true, true]);
      expect(sharer.controller.board.viewersMayDraw, isTrue);
      expect(sharer.kinds.last, 'open');
    });

    test('a viewer has no pen until the server lets it send', () {
      var mayPublish = false;
      final viewer = Device('viewer', mayPublish: () => mayPublish)
        ..controller.setSharer('sharer');
      viewer.controller.receive(
        'sharer',
        encodeAnnotation({'t': 'open', 'v': true}),
      );
      expect(viewer.controller.canDraw, isFalse);
      mayPublish = true;
      viewer.controller.permissionsChanged();
      expect(viewer.controller.canDraw, isTrue);
    });

    test('what the sharer sends before the viewer knows them still counts', () {
      final sharer = Device('sharer')..controller.setSharer('sharer');
      sharer.controller
        ..setViewersMayDraw(true)
        ..setTool(AnnotationTool.pen)
        ..begin(const Offset(0.5, 0.5))
        ..end();
      sharer.sent.clear();
      sharer.controller.sendStateTo('viewer');

      final viewer = Device('viewer');
      sharer.deliverTo(viewer);
      expect(viewer.controller.board.strokes, isEmpty);
      viewer.controller.setSharer('sharer');
      expect(viewer.controller.board.strokes, hasLength(1));
      expect(viewer.controller.board.viewersMayDraw, isTrue);
    });
  });

  group('AnnotationController', () {
    test('a drawn line reaches another device', () {
      final sharer = Device('sharer');
      final viewer = Device('viewer');
      sharer.controller.setSharer('sharer');
      viewer.controller.setSharer('sharer');
      viewer.sent.clear();

      sharer.controller
        ..setTool(AnnotationTool.pen)
        ..begin(const Offset(0.1, 0.1))
        ..extend(const Offset(0.2, 0.3))
        ..extend(const Offset(0.4, 0.5))
        ..end();
      expect(sharer.kinds, ['begin', 'points', 'end']);

      sharer.deliverTo(viewer);
      final stroke = viewer.controller.board.strokes.single;
      expect(stroke.author, 'sharer');
      expect(stroke.points, [
        const Offset(0.1, 0.1),
        const Offset(0.2, 0.3),
        const Offset(0.4, 0.5),
      ]);
    });

    test('a viewer asks the sharer for what is drawn and gets it', () {
      final sharer = Device('sharer');
      sharer.controller
        ..setSharer('sharer')
        ..setViewersMayDraw(true)
        ..setTool(AnnotationTool.pen)
        ..begin(const Offset(0.5, 0.5))
        ..end();
      sharer.sent.clear();

      final viewer = Device('viewer');
      viewer.controller.setSharer('sharer');
      expect(viewer.sent.single.$1['t'], 'sync');
      expect(viewer.sent.single.$2, ['sharer']);
      viewer.deliverTo(sharer);

      expect(sharer.kinds, ['open', 'stroke']);
      expect(
        sharer.sent.every((packet) => packet.$2!.single == 'viewer'),
        isTrue,
      );
      sharer.deliverTo(viewer);
      expect(viewer.controller.canDraw, isTrue);
      expect(viewer.controller.board.strokes.single.points, [
        const Offset(0.5, 0.5),
      ]);
    });

    test('a viewer cannot draw until allowed, and stops when it ends', () {
      final sharer = Device('sharer')..controller.setSharer('sharer');
      final viewer = Device('viewer')..controller.setSharer('sharer');
      viewer.sent.clear();

      viewer.controller
        ..setTool(AnnotationTool.pen)
        ..begin(const Offset(0.1, 0.1));
      expect(viewer.controller.tool, AnnotationTool.none);
      expect(viewer.sent, isEmpty);

      sharer.controller.setViewersMayDraw(true);
      sharer.deliverTo(viewer);
      sharer.sent.clear();
      viewer.controller
        ..setTool(AnnotationTool.pen)
        ..begin(const Offset(0.1, 0.1))
        ..extend(const Offset(0.2, 0.2));

      sharer.controller.setViewersMayDraw(false);
      sharer.deliverTo(viewer);
      expect(viewer.controller.canDraw, isFalse);
      viewer.controller.extend(const Offset(0.3, 0.3));
      // The unsent points of the stopped line are dropped.
      expect(viewer.kinds, ['begin']);
    });

    test('the eraser takes the nearest own line', () {
      final sharer = Device('sharer')..controller.setSharer('sharer');
      sharer.controller
        ..setTool(AnnotationTool.pen)
        ..begin(const Offset(0.1, 0.1))
        ..end()
        ..begin(const Offset(0.9, 0.9))
        ..end()
        ..setTool(AnnotationTool.eraser)
        ..eraseAt(const Offset(0.89, 0.9), const Size(1000, 500));
      expect(
        sharer.controller.board.strokes.single.points.single,
        const Offset(0.1, 0.1),
      );
      expect(sharer.kinds.last, 'erase');
    });

    test('many points go out in more than one packet', () {
      final sharer = Device('sharer')..controller.setSharer('sharer');
      sharer.controller
        ..setTool(AnnotationTool.pen)
        ..begin(Offset.zero);
      for (var i = 0; i < AnnotationController.pointsPerPacket + 10; i++) {
        sharer.controller.extend(Offset(i / 1000, 0));
      }
      sharer.controller.end();
      expect(sharer.kinds, ['begin', 'points', 'points', 'end']);
    });
  });

  test('viewers paint nothing over a picture that shows the drawings', () {
    final sharer = Device('sharer')..controller.setSharer('sharer');
    final viewer = Device('viewer')..controller.setSharer('sharer');
    final other = Device('other')..controller.setSharer('sharer');
    expect(viewer.controller.paintsStrokes, isTrue);

    sharer.controller.setInPicture(true);
    sharer.deliverTo(viewer);
    expect(viewer.controller.board.inPicture, isTrue);
    expect(viewer.controller.paintsStrokes, isFalse);
    expect(sharer.controller.paintsStrokes, isTrue);

    // Only the sharer says so.
    other.controller.receive(
      'viewer',
      encodeAnnotation({'t': 'picture', 'v': true}),
    );
    expect(other.controller.board.inPicture, isFalse);

    // Someone who comes later hears it too.
    sharer.sent.clear();
    sharer.controller.sendStateTo('other');
    sharer.deliverTo(other);
    expect(other.controller.board.inPicture, isTrue);

    // A new share starts over.
    viewer.controller.setSharer(null);
    expect(viewer.controller.board.inPicture, isFalse);
  });

  testWidgets('dragging the pen over the layer draws a line', (tester) async {
    final device = Device('sharer')..controller.setSharer('sharer');
    device.controller.setTool(AnnotationTool.pen);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: AnnotationLayer(controller: device.controller),
          ),
        ),
      ),
    );
    final layer = find.byKey(const ValueKey('annotation-layer'));
    final topLeft = tester.getTopLeft(layer);
    final gesture = await tester.startGesture(topLeft + const Offset(100, 50));
    await gesture.moveBy(const Offset(100, 50));
    await gesture.up();
    await tester.pump();

    final stroke = device.controller.board.strokes.single;
    expect(stroke.points.first, const Offset(0.25, 0.25));
    expect(stroke.points.last, const Offset(0.5, 0.5));
    expect(device.kinds.first, 'begin');
    expect(device.kinds.last, 'end');
    device.controller.dispose();
  });
}
