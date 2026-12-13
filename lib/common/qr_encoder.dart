import 'dart:convert';
import 'dart:typed_data';

/// Minimal, self-contained ISO/IEC 18004 QR Code encoder (EC Level L, Byte mode,
/// Versions 1–10 supporting up to 271 UTF-8 bytes) with zero external packages.
class QrMatrix {
  final int size;
  final List<List<bool>> modules;

  const QrMatrix._(this.size, this.modules);

  static final _gfExp = _initGfExp();
  static final _gfLog = _initGfLog(_gfExp);

  static List<int> _initGfExp() {
    final exp = List<int>.filled(512, 0);
    var x = 1;
    for (var i = 0; i < 255; i++) {
      exp[i] = x;
      x <<= 1;
      if ((x & 0x100) != 0) x ^= 0x11d;
    }
    for (var i = 255; i < 512; i++) {
      exp[i] = exp[i - 255];
    }
    return exp;
  }

  static List<int> _initGfLog(List<int> exp) {
    final log = List<int>.filled(256, 0);
    for (var i = 0; i < 255; i++) {
      log[exp[i]] = i;
    }
    return log;
  }

  static int _gfMul(int a, int b) {
    if (a == 0 || b == 0) return 0;
    return _gfExp[_gfLog[a] + _gfLog[b]];
  }

  static List<int> _rsGenerator(int ecLen) {
    var poly = <int>[1];
    for (var i = 0; i < ecLen; i++) {
      final root = _gfExp[i];
      final next = List<int>.filled(poly.length + 1, 0);
      for (var j = 0; j < poly.length; j++) {
        next[j] ^= poly[j];
        next[j + 1] ^= _gfMul(poly[j], root);
      }
      poly = next;
    }
    return poly;
  }

  static List<int> _rsRemainder(List<int> data, int ecLen) {
    final gen = _rsGenerator(ecLen);
    final res = List<int>.filled(ecLen, 0);
    for (final byte in data) {
      final factor = byte ^ res[0];
      res.setRange(0, ecLen - 1, res.sublist(1));
      res[ecLen - 1] = 0;
      for (var j = 0; j < ecLen; j++) {
        res[j] ^= _gfMul(gen[j + 1], factor);
      }
    }
    return res;
  }

  // (version, dataCodewords, ecPerBlock, group1Blocks, group1Len, group2Blocks, group2Len, alignments)
  static const _specs = [
    (1, 19, 7, 1, 19, 0, 0, <int>[]),
    (2, 34, 10, 1, 34, 0, 0, [6, 18]),
    (3, 55, 15, 1, 55, 0, 0, [6, 22]),
    (4, 80, 20, 1, 80, 0, 0, [6, 26]),
    (5, 108, 26, 1, 108, 0, 0, [6, 30]),
    (6, 136, 18, 2, 68, 0, 0, [6, 34]),
    (7, 156, 20, 2, 78, 0, 0, [6, 22, 38]),
    (8, 194, 24, 2, 97, 0, 0, [6, 24, 42]),
    (9, 232, 30, 2, 116, 0, 0, [6, 26, 46]),
    (10, 274, 18, 2, 68, 2, 69, [6, 28, 50]),
  ];

  /// Encodes [text] as UTF-8 bytes into an ISO 18004 QR matrix, or null if
  /// [text] exceeds Version 10-L capacity (271 UTF-8 bytes).
  static QrMatrix? encode(String text) {
    final bytes = utf8.encode(text);
    (int, int, int, int, int, int, int, List<int>)? chosen;
    for (final spec in _specs) {
      final version = spec.$1;
      final dataCodewords = spec.$2;
      final countBits = version <= 9 ? 8 : 16;
      final neededBits = 4 + countBits + bytes.length * 8;
      if (neededBits <= dataCodewords * 8) {
        chosen = spec;
        break;
      }
    }
    if (chosen == null) return null;

    final version = chosen.$1;
    final totalData = chosen.$2;
    final ecPerBlock = chosen.$3;
    final g1Blocks = chosen.$4;
    final g1Len = chosen.$5;
    final g2Blocks = chosen.$6;
    final g2Len = chosen.$7;
    final alignments = chosen.$8;

    // 1) Encode Byte-mode data codewords.
    final bits = <int>[];
    void pushBits(int val, int len) {
      for (var i = len - 1; i >= 0; i--) {
        bits.add((val >> i) & 1);
      }
    }

    pushBits(0x4, 4); // Byte mode indicator
    pushBits(bytes.length, version <= 9 ? 8 : 16);
    for (final b in bytes) {
      pushBits(b, 8);
    }
    final maxDataBits = totalData * 8;
    final terminatorLen = (maxDataBits - bits.length).clamp(0, 4);
    pushBits(0, terminatorLen);
    while (bits.length % 8 != 0) {
      bits.add(0);
    }
    const padBytes = [0xec, 0x11];
    var padIdx = 0;
    while (bits.length < maxDataBits) {
      pushBits(padBytes[padIdx & 1], 8);
      padIdx++;
    }

    final dataBytes = Uint8List(totalData);
    for (var i = 0; i < totalData; i++) {
      var byteVal = 0;
      for (var b = 0; b < 8; b++) {
        byteVal = (byteVal << 1) | bits[i * 8 + b];
      }
      dataBytes[i] = byteVal;
    }

    // 2) Split into RS blocks & interleave.
    final dataBlocks = <List<int>>[];
    final ecBlocks = <List<int>>[];
    var offset = 0;
    for (var i = 0; i < g1Blocks; i++) {
      final block = dataBytes.sublist(offset, offset + g1Len);
      offset += g1Len;
      dataBlocks.add(block);
      ecBlocks.add(_rsRemainder(block, ecPerBlock));
    }
    for (var i = 0; i < g2Blocks; i++) {
      final block = dataBytes.sublist(offset, offset + g2Len);
      offset += g2Len;
      dataBlocks.add(block);
      ecBlocks.add(_rsRemainder(block, ecPerBlock));
    }

    final codewords = <int>[];
    final maxBlockLen = g2Len > g1Len ? g2Len : g1Len;
    for (var col = 0; col < maxBlockLen; col++) {
      for (final block in dataBlocks) {
        if (col < block.length) codewords.add(block[col]);
      }
    }
    for (var col = 0; col < ecPerBlock; col++) {
      for (final block in ecBlocks) {
        codewords.add(block[col]);
      }
    }

    // 3) Lay out function patterns & reserve format/version modules.
    final size = 17 + version * 4;
    final grid = List.generate(size, (_) => List<bool>.filled(size, false));
    final isFunc = List.generate(size, (_) => List<bool>.filled(size, false));

    void setFunc(int r, int c, bool dark) {
      if (r >= 0 && r < size && c >= 0 && c < size) {
        grid[r][c] = dark;
        isFunc[r][c] = true;
      }
    }

    void drawFinder(int top, int left) {
      for (var dr = -1; dr <= 7; dr++) {
        for (var dc = -1; dc <= 7; dc++) {
          final r = top + dr;
          final c = left + dc;
          if (r < 0 || r >= size || c < 0 || c >= size) continue;
          final inOuter = dr == 0 || dr == 6 || dc == 0 || dc == 6;
          final inCenter = dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4;
          final sep = dr == -1 || dr == 7 || dc == -1 || dc == 7;
          setFunc(r, c, !sep && (inOuter || inCenter));
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    for (final cr in alignments) {
      for (final cc in alignments) {
        if (isFunc[cr][cc]) continue;
        for (var dr = -2; dr <= 2; dr++) {
          for (var dc = -2; dc <= 2; dc++) {
            final dark = dr.abs() == 2 || dc.abs() == 2 || (dr == 0 && dc == 0);
            setFunc(cr + dr, cc + dc, dark);
          }
        }
      }
    }

    for (var i = 8; i < size - 8; i++) {
      setFunc(6, i, i.isEven);
      setFunc(i, 6, i.isEven);
    }

    // Reserve format areas.
    for (var i = 0; i <= 8; i++) {
      if (i != 6) {
        setFunc(8, i, false);
        setFunc(i, 8, false);
      }
    }
    for (var i = 0; i < 8; i++) {
      setFunc(8, size - 1 - i, false);
      if (i < 7) setFunc(size - 1 - i, 8, false);
    }
    setFunc(size - 8, 8, true); // Dark module

    if (version >= 7) {
      final verBits = _versionInfoBits(version);
      for (var i = 0; i < 18; i++) {
        final dark = ((verBits >> i) & 1) == 1;
        final a = size - 11 + (i % 3);
        final b = i ~/ 3;
        setFunc(a, b, dark);
        setFunc(b, a, dark);
      }
    }

    // 4) Place data + EC bits in zigzag columns.
    final bitStream = <int>[];
    for (final cw in codewords) {
      for (var b = 7; b >= 0; b--) {
        bitStream.add((cw >> b) & 1);
      }
    }
    var bitIdx = 0;
    var upward = true;
    for (var right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right--;
      for (var step = 0; step < size; step++) {
        final r = upward ? (size - 1 - step) : step;
        for (var dx = 0; dx < 2; dx++) {
          final c = right - dx;
          if (!isFunc[r][c]) {
            grid[r][c] = bitIdx < bitStream.length && bitStream[bitIdx] == 1;
            bitIdx++;
          }
        }
      }
      upward = !upward;
    }

    // 5) Evaluate all 8 masks and choose lowest penalty.
    var bestMask = 0;
    var bestPenalty = 1 << 30;
    List<List<bool>>? bestGrid;

    for (var mask = 0; mask < 8; mask++) {
      final candidate = List.generate(
        size,
        (r) => List.generate(size, (c) {
          if (isFunc[r][c]) return grid[r][c];
          final flip = switch (mask) {
            0 => (r + c) % 2 == 0,
            1 => r % 2 == 0,
            2 => c % 3 == 0,
            3 => (r + c) % 3 == 0,
            4 => ((r ~/ 2) + (c ~/ 3)) % 2 == 0,
            5 => ((r * c) % 2 + (r * c) % 3) == 0,
            6 => (((r * c) % 2 + (r * c) % 3) % 2) == 0,
            _ => (((r + c) % 2 + (r * c) % 3) % 2) == 0,
          };
          return flip ? !grid[r][c] : grid[r][c];
        }),
      );
      _applyFormatBits(candidate, mask);
      final penalty = _penaltyScore(candidate);
      if (penalty < bestPenalty) {
        bestPenalty = penalty;
        bestMask = mask;
        bestGrid = candidate;
      }
    }

    assert(bestMask >= 0 && bestGrid != null);
    return QrMatrix._(size, bestGrid!);
  }

  static int _formatInfoBits(int mask) {
    // EC Level L = 01 (bits 4..3), mask = bits 2..0
    final data = (0x1 << 3) | (mask & 0x7);
    var rem = data << 10;
    const gen = 0x537;
    for (var i = 14; i >= 10; i--) {
      if (((rem >> i) & 1) != 0) {
        rem ^= gen << (i - 10);
      }
    }
    return ((data << 10) | rem) ^ 0x5412;
  }

  static int _versionInfoBits(int version) {
    var rem = version << 12;
    const gen = 0x1f25;
    for (var i = 17; i >= 12; i--) {
      if (((rem >> i) & 1) != 0) {
        rem ^= gen << (i - 12);
      }
    }
    return (version << 12) | rem;
  }

  static void _applyFormatBits(List<List<bool>> grid, int mask) {
    final size = grid.length;
    final bits = _formatInfoBits(mask);
    for (var i = 0; i < 15; i++) {
      final dark = ((bits >> i) & 1) == 1;
      if (i < 6) {
        grid[i][8] = dark;
      } else if (i < 8) {
        grid[i + 1][8] = dark;
      } else {
        grid[size - 15 + i][8] = dark;
      }

      if (i < 8) {
        grid[8][size - 1 - i] = dark;
      } else if (i < 9) {
        grid[8][15 - i] = dark;
      } else {
        grid[8][15 - i - 1] = dark;
      }
    }
  }

  static int _penaltyScore(List<List<bool>> grid) {
    final n = grid.length;
    var score = 0;

    // Rule 1: 5+ same-color in row/col.
    for (var r = 0; r < n; r++) {
      var run = 1;
      for (var c = 1; c < n; c++) {
        if (grid[r][c] == grid[r][c - 1]) {
          run++;
        } else {
          if (run >= 5) score += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) score += 3 + (run - 5);
    }
    for (var c = 0; c < n; c++) {
      var run = 1;
      for (var r = 1; r < n; r++) {
        if (grid[r][c] == grid[r - 1][c]) {
          run++;
        } else {
          if (run >= 5) score += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) score += 3 + (run - 5);
    }

    // Rule 2: 2x2 blocks.
    for (var r = 0; r < n - 1; r++) {
      for (var c = 0; c < n - 1; c++) {
        final v = grid[r][c];
        if (v == grid[r][c + 1] &&
            v == grid[r + 1][c] &&
            v == grid[r + 1][c + 1]) {
          score += 3;
        }
      }
    }

    // Rule 4: dark ratio.
    var darkCount = 0;
    for (final row in grid) {
      for (final cell in row) {
        if (cell) darkCount++;
      }
    }
    final pct = (darkCount * 100) ~/ (n * n);
    final prev5 = (pct ~/ 5) * 5;
    final next5 = prev5 + 5;
    final d1 = (prev5 - 50).abs() ~/ 5;
    final d2 = (next5 - 50).abs() ~/ 5;
    score += (d1 < d2 ? d1 : d2) * 10;
    return score;
  }
}
