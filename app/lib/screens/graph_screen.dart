import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/menu_entry.dart';
import '../widgets/note_colors.dart';
import 'editor_screen.dart';

/// The notes of the open notebook as dots and their links as lines, laid
/// out so linked notes stay close. With [focus], the notes around that one
/// only. Tapping a note picks it and shows its links; tapping it again
/// opens it.
class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key, this.focus});

  /// The note whose neighbourhood shows; the whole notebook without.
  final String? focus;

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _Node {
  _Node(this.note, this.pos);

  final NoteSummary note;
  Offset pos;
  Offset vel = Offset.zero;
  int degree = 0;

  /// Held by a finger or the mouse: the layout leaves it where it is.
  bool held = false;

  double get radius => 5 + 1.6 * sqrt(degree);
}

class _GraphScreenState extends State<GraphScreen> with SingleTickerProviderStateMixin {
  LinkGraph? _graph;
  Object? _error;

  /// How many links away from [GraphScreen.focus] notes still show.
  int _depth = 2;

  /// The whole notebook shows notes without links too.
  bool _orphans = true;

  List<_Node> _nodes = [];
  List<(int, int)> _links = [];

  /// The nodes linked with each one, either way.
  List<Set<int>> _neighbours = [];
  int? _selected;

  /// The notes' titles laid out, kept between frames.
  final Map<String, TextPainter> _labels = {};

  /// Cools down from 1 as the layout settles; it stops below [_rest].
  double _heat = 1;
  static const _rest = 0.004;
  late final Ticker _ticker = createTicker((_) => _step());

  /// Counts frames, to repaint the graph without building the screen.
  final _repaint = ValueNotifier(0);

  Offset _pan = Offset.zero;
  double _scale = 1;
  Size _size = Size.zero;
  bool _fitted = false;

  /// The view was zoomed or moved by hand, so it no longer fits itself.
  bool _moved = false;

  // A gesture in progress: the node it moves, or the view.
  int? _dragging;
  double _startScale = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The theme may have changed.
    _clearLabels();
  }

  void _clearLabels() {
    for (final l in _labels.values) {
      l.dispose();
    }
    _labels.clear();
  }

  @override
  void dispose() {
    _clearLabels();
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final graph = await state.api.getLinkGraph(GetLinkGraphRequest(notebookId: state.current!.id));
      if (!mounted) return;
      _clearLabels();
      setState(() {
        _graph = graph;
        _error = null;
      });
      _build();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Picks the notes to show and starts laying them out, keeping the places
  /// of the notes that showed already.
  void _build() {
    final graph = _graph;
    if (graph == null) return;
    final n = graph.notes.length;
    final adjacent = List.generate(n, (_) => <int>{});
    for (final l in graph.links) {
      adjacent[l.from].add(l.to);
      adjacent[l.to].add(l.from);
    }
    final Set<int> shown;
    final focus = widget.focus == null ? -1 : graph.notes.indexWhere((s) => s.path == widget.focus);
    if (widget.focus != null) {
      shown = {if (focus >= 0) focus};
      var ring = shown.toSet();
      for (var d = 0; d < _depth; d++) {
        ring = {for (final i in ring) ...adjacent[i]}.difference(shown);
        shown.addAll(ring);
      }
    } else {
      shown = {
        for (var i = 0; i < n; i++)
          if (_orphans || adjacent[i].isNotEmpty) i,
      };
    }
    final old = {for (final node in _nodes) node.note.path: node.pos};
    final order = shown.toList()..sort();
    final at = {for (final (k, i) in order.indexed) i: k};
    final spread = 30.0 * sqrt(order.length + 1);
    final random = Random(order.length);
    _nodes = [
      for (final i in order)
        _Node(
          graph.notes[i],
          old[graph.notes[i].path] ??
              (i == focus
                  ? Offset.zero
                  : Offset.fromDirection(random.nextDouble() * 2 * pi, spread * sqrt(random.nextDouble()))),
        ),
    ];
    _links = [
      for (final l in graph.links)
        if (at[l.from] case final a? when at.containsKey(l.to)) (a, at[l.to]!),
    ];
    _neighbours = List.generate(_nodes.length, (_) => <int>{});
    for (final (a, b) in _links) {
      _neighbours[a].add(b);
      _neighbours[b].add(a);
    }
    for (final (k, node) in _nodes.indexed) {
      node.degree = _neighbours[k].length;
    }
    _selected = null;
    _fitted = _moved = false;
    _heat = 1;
    if (!_ticker.isActive) _ticker.start();
    setState(() {});
  }

  /// One step of the layout: notes push each other away, links pull them
  /// together and everything drifts to the middle.
  void _step() {
    final nodes = _nodes;
    final count = nodes.length;
    final force = List.filled(count, Offset.zero);
    for (var i = 0; i < count; i++) {
      final a = nodes[i].pos;
      for (var j = i + 1; j < count; j++) {
        var d = a - nodes[j].pos;
        var dist2 = d.distanceSquared;
        if (dist2 < 0.01) {
          d = Offset.fromDirection(i * 2.4 + j);
          dist2 = 1;
        }
        if (dist2 > 250000) continue;
        final push = d * (1200 / (dist2 * sqrt(dist2)));
        force[i] += push;
        force[j] -= push;
      }
    }
    for (final (a, b) in _links) {
      final d = nodes[b].pos - nodes[a].pos;
      final dist = max(d.distance, 0.1);
      final pull = d * ((dist - 70) * 0.04 / dist);
      force[a] += pull;
      force[b] -= pull;
    }
    for (var i = 0; i < count; i++) {
      final node = nodes[i];
      if (node.held) {
        node.vel = Offset.zero;
        continue;
      }
      final f = force[i] - node.pos * 0.01;
      node.vel = (node.vel + f * _heat) * 0.6;
      final speed = node.vel.distance;
      if (speed > 30) node.vel = node.vel * (30 / speed);
      node.pos += node.vel;
    }
    _heat *= 0.985;
    if (!_fitted && (_heat < 0.3 || count < 2)) _fit();
    if (_heat < _rest && _dragging == null) {
      _ticker.stop();
      if (!_moved) _fit();
    }
    _repaint.value++;
  }

  void _reheat([double heat = 0.3]) {
    _heat = max(_heat, heat);
    if (!_ticker.isActive) _ticker.start();
  }

  /// Zooms and pans so every note shows.
  void _fit() {
    if (_nodes.isEmpty || _size.isEmpty) return;
    _fitted = true;
    var box = Rect.fromCircle(center: _nodes.first.pos, radius: 1);
    for (final n in _nodes) {
      box = box.expandToInclude(Rect.fromCircle(center: n.pos, radius: n.radius));
    }
    final room = Size(max(1, _size.width - 96), max(1, _size.height - 96));
    _scale = min(2.0, min(room.width / max(box.width, 1), room.height / max(box.height, 1))).clamp(0.05, 2.0);
    _pan = -box.center * _scale;
    _repaint.value++;
  }

  Offset _toWorld(Offset local) => (local - _size.center(Offset.zero) - _pan) / _scale;

  int? _nodeAt(Offset local) {
    final w = _toWorld(local);
    int? best;
    var bestDist = double.infinity;
    for (final (i, n) in _nodes.indexed) {
      final dist = (n.pos - w).distance;
      if (dist < n.radius + 14 / _scale && dist < bestDist) {
        best = i;
        bestDist = dist;
      }
    }
    return best;
  }

  void _zoom(double factor, Offset local) {
    _moved = true;
    final before = _toWorld(local);
    _scale = (_scale * factor).clamp(0.05, 6.0);
    _pan = local - _size.center(Offset.zero) - before * _scale;
    _repaint.value++;
  }

  Future<void> _open(NoteSummary note) async {
    final state = AppScope.read(context);
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(notebook: state.current!, path: note.path),
      ),
    );
    if (changed == true) {
      state.changed();
      if (mounted) await _load();
    }
  }

  void _tap(Offset local) {
    final hit = _nodeAt(local);
    if (hit != null && hit == _selected) {
      _open(_nodes[hit].note);
      return;
    }
    setState(() => _selected = hit);
    _repaint.value++;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final focus = widget.focus;
    final graph = _graph;
    final focusTitle = focus == null
        ? null
        : graph?.notes.where((n) => n.path == focus).firstOrNull?.title ?? focus.split('/').last;
    final selected = _selected == null || _selected! >= _nodes.length ? null : _nodes[_selected!];
    return Scaffold(
      appBar: AppBar(
        title: Text(focusTitle == null ? 'Graph' : 'Links of $focusTitle', overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Show all',
            icon: const Icon(Icons.fit_screen_outlined),
            onPressed: () {
              _moved = false;
              _fit();
            },
          ),
          PopupMenuButton<Object>(
            onSelected: (v) {
              if (v is int) {
                _depth = v;
              } else if (v == 'orphans') {
                _orphans = !_orphans;
              } else if (v == 'whole') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const GraphScreen()));
                return;
              }
              _build();
            },
            itemBuilder: (_) => [
              if (focus != null) ...[
                for (final d in const [1, 2, 3])
                  PopupMenuItem(
                    value: d,
                    child: MenuEntry(
                      Icons.hub_outlined,
                      d == 1 ? 'Linked notes' : '$d links away',
                      checked: d == _depth,
                    ),
                  ),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'whole', child: MenuEntry(Icons.bubble_chart_outlined, 'Whole notebook')),
              ] else
                PopupMenuItem(
                  value: 'orphans',
                  child: MenuEntry(Icons.scatter_plot_outlined, 'Notes without links', checked: _orphans),
                ),
            ],
          ),
        ],
      ),
      body: graph == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Padding(padding: const EdgeInsets.all(24), child: Text(errorText(_error!))),
            )
          : _nodes.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No links between notes yet. Link a note with [[its title]] to see it here.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _size = constraints.biggest;
                      return Listener(
                        onPointerSignal: (e) {
                          if (e is PointerScrollEvent) _zoom(e.scrollDelta.dy > 0 ? 0.9 : 1.1, e.localPosition);
                        },
                        child: GestureDetector(
                          onTapUp: (d) => _tap(d.localPosition),
                          onDoubleTapDown: (d) => _zoom(1.6, d.localPosition),
                          onDoubleTap: () {},
                          onScaleStart: (d) {
                            _startScale = _scale;
                            _dragging = d.pointerCount == 1 ? _nodeAt(d.localFocalPoint) : null;
                            if (_dragging case final i?) {
                              _nodes[i].held = true;
                              _reheat();
                            }
                          },
                          onScaleUpdate: (d) {
                            if (_dragging case final i?) {
                              _nodes[i].pos += d.focalPointDelta / _scale;
                              _reheat(0.1);
                              return;
                            }
                            _moved = true;
                            if (d.scale != 1) {
                              final before = _toWorld(d.localFocalPoint - d.focalPointDelta);
                              _scale = (_startScale * d.scale).clamp(0.05, 6.0);
                              _pan = d.localFocalPoint - _size.center(Offset.zero) - before * _scale;
                            } else {
                              _pan += d.focalPointDelta;
                            }
                            _repaint.value++;
                          },
                          onScaleEnd: (_) {
                            if (_dragging case final i? when i < _nodes.length) _nodes[i].held = false;
                            _dragging = null;
                          },
                          child: ClipRect(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _GraphPainter(this, theme, Directionality.of(context)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (selected != null)
                  Material(
                    color: theme.colorScheme.surfaceContainer,
                    child: SafeArea(
                      top: false,
                      child: ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(selected.note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          [
                            selected.note.path,
                            switch (selected.degree) {
                              0 => 'no links',
                              1 => '1 link',
                              final n => '$n links',
                            },
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: FilledButton.tonal(onPressed: () => _open(selected.note), child: const Text('Open')),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.s, this.theme, this.direction) : super(repaint: s._repaint);

  final _GraphScreenState s;
  final ThemeData theme;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = theme.colorScheme;
    final nodes = s._nodes;
    final selected = s._selected;
    final near = selected == null || selected >= nodes.length ? null : {selected, ...s._neighbours[selected]};
    final origin = size.center(Offset.zero) + s._pan;
    Offset screen(Offset world) => origin + world * s._scale;

    final line = Paint()
      ..strokeWidth = 1
      ..color = colors.outlineVariant;
    final strong = Paint()
      ..strokeWidth = 2
      ..color = colors.primary;
    for (final (a, b) in s._links) {
      final lit = near != null && (a == selected || b == selected);
      if (near != null && !lit) {
        line.color = colors.outlineVariant.withValues(alpha: 0.35);
      } else {
        line.color = colors.outlineVariant;
      }
      canvas.drawLine(screen(nodes[a].pos), screen(nodes[b].pos), lit ? strong : line);
    }

    final focus = s.widget.focus;
    final labels = s._scale >= 0.7 || nodes.length <= 30;
    for (final (i, n) in nodes.indexed) {
      final faded = near != null && !near.contains(i);
      final archived = n.note.archived;
      final base = noteColorIn(theme.brightness, n.note.color) ?? colors.primary;
      final alpha = (faded ? 0.25 : 1.0) * (archived ? 0.5 : 1.0);
      final center = screen(n.pos);
      final r = n.radius * sqrt(s._scale).clamp(0.6, 1.6);
      canvas.drawCircle(center, r, Paint()..color = base.withValues(alpha: alpha));
      if (i == selected || n.note.path == focus) {
        canvas.drawCircle(
          center,
          r + 3,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = i == selected ? colors.tertiary : colors.primary,
        );
      } else if (n.note.color.isNotEmpty) {
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = colors.outline.withValues(alpha: alpha),
        );
      }
      if (!(labels || (near?.contains(i) ?? false) || n.note.path == focus) || faded) continue;
      final label = s._labels[n.note.path] ??= TextPainter(
        text: TextSpan(
          text: n.note.title,
          style: theme.textTheme.labelSmall?.copyWith(color: colors.onSurface),
        ),
        textDirection: direction,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: 160);
      canvas.save();
      if (archived) canvas.saveLayer(null, Paint()..color = const Color(0x80000000));
      label.paint(canvas, center + Offset(-label.width / 2, r + 3));
      if (archived) canvas.restore();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_GraphPainter old) => old.theme != theme || old.s != s;
}
