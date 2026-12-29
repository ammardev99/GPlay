import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../game/g248_game.dart';
import '../utils/g248_constants.dart';
import 'g248_tile.dart';

enum G248Direction { left, right, up, down }

/// Result of processing one line (row or column) — from the sliding side
/// to the opposite side.
class _LineResult {
  final List<int> newLine;
  final List<_TileMove> moves;
  final bool changed;
  final int scoreGained;

  _LineResult({
    required this.newLine,
    required this.moves,
    required this.changed,
    required this.scoreGained,
  });
}

class _TileMove {
  final G248Tile tile;
  final int destIndex;          // index in the line
  final int? newValue;          // for merge survivors
  final bool isMergeSurvivor;
  final bool isMergeAbsorbed;
  int destRow = 0;
  int destCol = 0;

  _TileMove({
    required this.tile,
    required this.destIndex,
    this.newValue,
    this.isMergeSurvivor = false,
    this.isMergeAbsorbed = false,
  });

  _TileMove withDest(int r, int c) {
    destRow = r;
    destCol = c;
    return this;
  }
}

class G248Board extends PositionComponent
    with HasGameReference<G248Game> {
  static const int N = G248Sizes.gridSize;

  final List<List<int>> cells = List.generate(N, (_) => List.filled(N, 0));
  final List<G248Tile> tiles = [];

  double cellSize = 0;

  bool _pendingFinish = false;
  int _pendingScoreGain = 0;
  final List<G248Tile> _pendingAbsorptions = [];

  G248Board() : super(priority: 5, anchor: Anchor.topLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _layout(game.size);
    _spawnRandomTile(markAsNew: false);
    _spawnRandomTile(markAsNew: false);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layout(size);
  }

  void _layout(Vector2 gameSize) {
    if (gameSize.x <= 0 || gameSize.y <= 0) return;
    final boardSide =
        math.min(gameSize.x, gameSize.y) * G248Sizes.boardRatio;
    cellSize = boardSide / N;
    // ignore: unnecessary_this
    this.size = Vector2.all(boardSide);
    position = Vector2(
      (gameSize.x - boardSide) / 2,
      (gameSize.y - boardSide) / 2 + 30,
    );
  }

  Vector2 cellCenter(int row, int col) {
    return Vector2((col + 0.5) * cellSize, (row + 0.5) * cellSize);
  }

  double get tileSize => cellSize * (1 - G248Sizes.cellPaddingRatio * 2);

  // ── Spawning ────────────────────────────────────────────────

  void _spawnRandomTile({bool markAsNew = true}) {
    final empty = <(int, int)>[];
    for (var r = 0; r < N; r++) {
      for (var c = 0; c < N; c++) {
        if (cells[r][c] == 0) empty.add((r, c));
      }
    }
    if (empty.isEmpty) return;

    final (r, c) = empty[math.Random().nextInt(empty.length)];
    final value = math.Random().nextDouble() < 0.9 ? 2 : 4;
    cells[r][c] = value;

    final tile = G248Tile(
      value: value,
      position: cellCenter(r, c),
      size: Vector2.all(tileSize),
    );
    if (markAsNew) tile.markAsNew();
    add(tile);
    tiles.add(tile);
  }

  // ── Move ────────────────────────────────────────────────────

  void move(G248Direction direction) {
    if (_pendingFinish) return;
    if (!game.isPlaying) return;

    final allMoves = <_TileMove>[];
    final newCells = List.generate(N, (_) => List.filled(N, 0));
    var changed = false;
    var scoreGained = 0;

    (int, int) coordsFor(int lineIdx, int i) {
      switch (direction) {
        case G248Direction.left:
          return (lineIdx, i);
        case G248Direction.right:
          return (lineIdx, N - 1 - i);
        case G248Direction.up:
          return (i, lineIdx);
        case G248Direction.down:
          return (N - 1 - i, lineIdx);
      }
    }

    for (var lineIdx = 0; lineIdx < N; lineIdx++) {
      final lineValues = <int>[];
      final lineTiles = <G248Tile?>[];

      for (var i = 0; i < N; i++) {
        final (r, c) = coordsFor(lineIdx, i);
        lineValues.add(cells[r][c]);
        lineTiles.add(_tileAt(r, c));
      }

      final result = _processLine(lineValues, lineTiles);
      if (result.changed) changed = true;
      scoreGained += result.scoreGained;

      for (var i = 0; i < N; i++) {
        final (r, c) = coordsFor(lineIdx, i);
        newCells[r][c] = result.newLine[i];
      }

      for (final m in result.moves) {
        final (r, c) = coordsFor(lineIdx, m.destIndex);
        allMoves.add(m.withDest(r, c));
      }
    }

    if (!changed) return;

    // Commit new logical state
    for (var r = 0; r < N; r++) {
      for (var c = 0; c < N; c++) {
        cells[r][c] = newCells[r][c];
      }
    }

    // Animate tiles
    for (final m in allMoves) {
      m.tile.moveTo(cellCenter(m.destRow, m.destCol));
      if (m.isMergeAbsorbed) {
        m.tile.markAsAbsorbed();
        _pendingAbsorptions.add(m.tile);
      }
      if (m.isMergeSurvivor && m.newValue != null) {
        m.tile.setPendingValue(m.newValue!);
      }
    }

    _pendingScoreGain = scoreGained;
    _pendingFinish = true;

    game.onSlideSfx();
    if (scoreGained > 0) game.onMergeSfx();
  }

  G248Tile? _tileAt(int row, int col) {
    final center = cellCenter(row, col);
    for (final t in tiles) {
      if ((t.position - center).length < 1.0) return t;
    }
    return null;
  }

  _LineResult _processLine(
    List<int> lineValues,
    List<G248Tile?> lineTiles,
  ) {
    final newLine = List.filled(N, 0);
    final moves = <_TileMove>[];
    var changed = false;
    var scoreGained = 0;

    final nonZero = <(int, int)>[];
    for (var i = 0; i < N; i++) {
      if (lineValues[i] != 0) nonZero.add((i, lineValues[i]));
    }

    var writeIdx = 0;
    var i = 0;
    while (i < nonZero.length) {
      final (idx, value) = nonZero[i];
      final tile = lineTiles[idx]!;

      if (i + 1 < nonZero.length && nonZero[i + 1].$2 == value) {
        // Merge
        final nextIdx = nonZero[i + 1].$1;
        final nextTile = lineTiles[nextIdx]!;
        final merged = value * 2;

        newLine[writeIdx] = merged;
        scoreGained += merged;
        changed = true;

        moves.add(_TileMove(
          tile: tile,
          destIndex: writeIdx,
          newValue: merged,
          isMergeSurvivor: true,
        ));
        moves.add(_TileMove(
          tile: nextTile,
          destIndex: writeIdx,
          isMergeAbsorbed: true,
        ));

        writeIdx++;
        i += 2;
      } else {
        newLine[writeIdx] = value;
        if (writeIdx != idx) changed = true;

        moves.add(_TileMove(tile: tile, destIndex: writeIdx));

        writeIdx++;
        i++;
      }
    }

    return _LineResult(
      newLine: newLine,
      moves: moves,
      changed: changed,
      scoreGained: scoreGained,
    );
  }

  // ── Post-slide cleanup ──────────────────────────────────────

  @override
  void update(double dt) {
    super.update(dt);

    if (_pendingFinish) {
      final anySliding = tiles.any((t) => t.isSliding);
      if (!anySliding) _finishSlide();
    }
  }

  void _finishSlide() {
    _pendingFinish = false;

    for (final t in _pendingAbsorptions) {
      tiles.remove(t);
      t.removeFromParent();
    }
    _pendingAbsorptions.clear();

    _spawnRandomTile(markAsNew: true);

    if (_pendingScoreGain > 0) {
      game.addScore(_pendingScoreGain);
      _pendingScoreGain = 0;
    }

    if (!_hasValidMove()) {
      game.onGameOver();
    }
  }

  bool _hasValidMove() {
    for (var r = 0; r < N; r++) {
      for (var c = 0; c < N; c++) {
        if (cells[r][c] == 0) return true;
        if (c < N - 1 && cells[r][c] == cells[r][c + 1]) return true;
        if (r < N - 1 && cells[r][c] == cells[r + 1][c]) return true;
      }
    }
    return false;
  }

  void reset() {
    for (final t in tiles) {
      t.removeFromParent();
    }
    tiles.clear();
    _pendingAbsorptions.clear();
    _pendingFinish = false;
    _pendingScoreGain = 0;

    for (var r = 0; r < N; r++) {
      for (var c = 0; c < N; c++) {
        cells[r][c] = 0;
      }
    }

    _spawnRandomTile(markAsNew: false);
    _spawnRandomTile(markAsNew: false);
  }

  // ── Render (empty cells background) ─────────────────────────

  @override
  void render(Canvas canvas) {
    // Board backdrop
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(16),
      ),
      Paint()..color = G248Colors.boardBg,
    );

    // Empty cell slots
    final cellPaint = Paint()..color = G248Colors.cellEmpty;
    final cellRadius = Radius.circular(cellSize * 0.08);
    final padding = cellSize * G248Sizes.cellPaddingRatio;

    for (var r = 0; r < N; r++) {
      for (var c = 0; c < N; c++) {
        final rect = Rect.fromLTWH(
          c * cellSize + padding,
          r * cellSize + padding,
          cellSize - padding * 2,
          cellSize - padding * 2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, cellRadius),
          cellPaint,
        );
      }
    }
  }
}