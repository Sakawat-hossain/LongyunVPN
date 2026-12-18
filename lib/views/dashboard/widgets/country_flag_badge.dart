import 'dart:math' as math;

import 'package:flutter/material.dart';

const Set<String> _vectorFlagCodes = {
  'US',
  'HK',
  'JP',
  'SG',
  'KR',
  'TW',
  'GB',
  'DE',
  'FR',
  'CA',
  'AU',
  'RU',
  'IN',
  'VN',
  'NL',
  'CH',
  'TR',
  'MY',
  'TH',
  'ID',
  'PH',
  'BR',
  'AE',
  'IT',
  'ES',
  'SE',
  'PL',
  'UA',
  'CN',
  'BD',
  'PK',
  'NO',
  'FI',
  'DK',
  'AT',
  'BE',
  'IE',
  'RO',
  'CZ',
  'MX',
  'AR',
  'ZA',
  'NZ',
};

const List<(String, String)> _keywordToCountryCode = [
  ('美国', 'US'),
  ('USA', 'US'),
  ('UNITED STATES', 'US'),
  ('LOS ANGELES', 'US'),
  ('SILICON', 'US'),
  ('SAN JOSE', 'US'),
  ('SEATTLE', 'US'),
  ('NEW YORK', 'US'),
  ('DALLAS', 'US'),
  ('CHICAGO', 'US'),
  ('香港', 'HK'),
  ('HONG KONG', 'HK'),
  ('日本', 'JP'),
  ('JAPAN', 'JP'),
  ('TOKYO', 'JP'),
  ('OSAKA', 'JP'),
  ('新加坡', 'SG'),
  ('SINGAPORE', 'SG'),
  ('狮城', 'SG'),
  ('韩国', 'KR'),
  ('KOREA', 'KR'),
  ('SEOUL', 'KR'),
  ('春川', 'KR'),
  ('台湾', 'TW'),
  ('台灣', 'TW'),
  ('TAIWAN', 'TW'),
  ('TAIPEI', 'TW'),
  ('英国', 'GB'),
  ('UNITED KINGDOM', 'GB'),
  ('LONDON', 'GB'),
  ('德国', 'DE'),
  ('GERMANY', 'DE'),
  ('FRANKFURT', 'DE'),
  ('法国', 'FR'),
  ('FRANCE', 'FR'),
  ('PARIS', 'FR'),
  ('加拿大', 'CA'),
  ('CANADA', 'CA'),
  ('TORONTO', 'CA'),
  ('VANCOUVER', 'CA'),
  ('澳大利亚', 'AU'),
  ('澳洲', 'AU'),
  ('AUSTRALIA', 'AU'),
  ('SYDNEY', 'AU'),
  ('俄罗斯', 'RU'),
  ('RUSSIA', 'RU'),
  ('MOSCOW', 'RU'),
  ('印度尼西亚', 'ID'),
  ('印尼', 'ID'),
  ('INDONESIA', 'ID'),
  ('JAKARTA', 'ID'),
  ('印度', 'IN'),
  ('INDIA', 'IN'),
  ('MUMBAI', 'IN'),
  ('越南', 'VN'),
  ('VIETNAM', 'VN'),
  ('荷兰', 'NL'),
  ('NETHERLANDS', 'NL'),
  ('AMSTERDAM', 'NL'),
  ('瑞士', 'CH'),
  ('SWITZERLAND', 'CH'),
  ('ZURICH', 'CH'),
  ('土耳其', 'TR'),
  ('TURKEY', 'TR'),
  ('ISTANBUL', 'TR'),
  ('马来西亚', 'MY'),
  ('MALAYSIA', 'MY'),
  ('泰国', 'TH'),
  ('THAILAND', 'TH'),
  ('BANGKOK', 'TH'),
  ('菲律宾', 'PH'),
  ('PHILIPPINES', 'PH'),
  ('MANILA', 'PH'),
  ('巴西', 'BR'),
  ('BRAZIL', 'BR'),
  ('阿联酋', 'AE'),
  ('迪拜', 'AE'),
  ('DUBAI', 'AE'),
  ('意大利', 'IT'),
  ('ITALY', 'IT'),
  ('MILAN', 'IT'),
  ('西班牙', 'ES'),
  ('SPAIN', 'ES'),
  ('MADRID', 'ES'),
  ('瑞典', 'SE'),
  ('SWEDEN', 'SE'),
  ('波兰', 'PL'),
  ('POLAND', 'PL'),
  ('乌克兰', 'UA'),
  ('UKRAINE', 'UA'),
  ('中国', 'CN'),
  ('CHINA', 'CN'),
  ('孟加拉', 'BD'),
  ('BANGLADESH', 'BD'),
  ('DHAKA', 'BD'),
  ('达卡', 'BD'),
  ('CHITTAGONG', 'BD'),
  ('বাংলাদেশ', 'BD'),
  ('巴基斯坦', 'PK'),
  ('PAKISTAN', 'PK'),
  ('挪威', 'NO'),
  ('NORWAY', 'NO'),
  ('芬兰', 'FI'),
  ('FINLAND', 'FI'),
  ('丹麦', 'DK'),
  ('DENMARK', 'DK'),
  ('奥地利', 'AT'),
  ('AUSTRIA', 'AT'),
  ('比利时', 'BE'),
  ('BELGIUM', 'BE'),
  ('爱尔兰', 'IE'),
  ('IRELAND', 'IE'),
  ('罗马尼亚', 'RO'),
  ('ROMANIA', 'RO'),
  ('捷克', 'CZ'),
  ('CZECH', 'CZ'),
  ('墨西哥', 'MX'),
  ('MEXICO', 'MX'),
  ('阿根廷', 'AR'),
  ('ARGENTINA', 'AR'),
  ('南非', 'ZA'),
  ('SOUTH AFRICA', 'ZA'),
  ('新西兰', 'NZ'),
  ('NEW ZEALAND', 'NZ'),
];

final RegExp _codeTokenRegex = RegExp(
  r'(?:^|[^A-Z])(US|HK|JP|SG|KR|TW|UK|GB|DE|FR|CA|AU|RU|IN|VN|NL|CH|TR|MY|TH|ID|PH|BR|AE|IT|ES|SE|PL|UA|CN|BD|PK|NO|FI|DK|AT|BE|IE|RO|CZ|MX|AR|ZA|NZ)(?:$|[^A-Z])',
);

final RegExp _trailingNumberRegex = RegExp(r'\d\s*$');

/// Extracts a 2-letter uppercase ISO country code (or `null` for generic
////smart-connect groups) from [nodeName].
String? countryCodeForNode(String nodeName) {
  final trimmed = nodeName.trim();
  if (trimmed.isEmpty) return null;

  final runes = trimmed.runes.toList();
  for (var i = 0; i < runes.length - 1; i++) {
    final first = runes[i];
    final second = runes[i + 1];
    if (first >= 0x1F1E6 &&
        first <= 0x1F1FF &&
        second >= 0x1F1E6 &&
        second <= 0x1F1FF) {
      final code = String.fromCharCodes([
        0x41 + (first - 0x1F1E6),
        0x41 + (second - 0x1F1E6),
      ]);
      return code == 'UK' ? 'GB' : code;
    }
  }

  final upper = trimmed.toUpperCase();
  for (final (keyword, code) in _keywordToCountryCode) {
    if (upper.contains(keyword)) return code;
  }

  for (final match in _codeTokenRegex.allMatches(upper)) {
    final token = match.group(1);
    if (token == null) continue;
    // Skip data-unit labels such as "252 GB" rather than mistaking them for UK.
    if (token == 'GB') {
      final tokenStart = upper.indexOf('GB', match.start);
      if (tokenStart > 0 &&
          _trailingNumberRegex.hasMatch(upper.substring(0, tokenStart))) {
        continue;
      }
    }
    return token == 'UK' ? 'GB' : token;
  }
  return null;
}

/// Converts a 2-letter ASCII country [code] to its Unicode regional indicator
/// flag emoji, returning `'🌐'` if [code] is invalid.
String countryEmojiFromCode(String? code) {
  if (code == null || code.length != 2) return '🌐';
  final upper = (code == 'UK' ? 'GB' : code).toUpperCase();
  final a = upper.codeUnitAt(0);
  final b = upper.codeUnitAt(1);
  if (a < 0x41 || a > 0x5A || b < 0x41 || b > 0x5A) return '🌐';
  return String.fromCharCodes([0x1F1E6 + (a - 0x41), 0x1F1E6 + (b - 0x41)]);
}

/// Crisp circular full-color vector flag badge for proxy nodes and node picker
/// rows. Renders identically across Windows, macOS, Linux, and Android without
/// relying on OS emoji flag fonts.
class CountryFlagBadge extends StatelessWidget {
  final String nodeName;
  final double size;

  const CountryFlagBadge({
    super.key,
    required this.nodeName,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final code = countryCodeForNode(nodeName);
    final borderColor = isLight
        ? Colors.black.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.16);

    final Widget inner;
    if (code == null) {
      inner = Container(
        color: theme.colorScheme.surfaceContainerHigh,
        alignment: Alignment.center,
        child: Icon(
          Icons.public_rounded,
          size: size * 0.54,
          color: theme.colorScheme.primary,
        ),
      );
    } else if (_vectorFlagCodes.contains(code)) {
      inner = CustomPaint(
        size: Size.square(size),
        painter: _VectorFlagPainter(code),
      );
    } else {
      final hue = ((code.codeUnitAt(0) * 31 + code.codeUnitAt(1) * 17) % 360)
          .toDouble();
      final bg = HSLColor.fromAHSL(1.0, hue, 0.62, 0.45).toColor();
      inner = Container(
        color: bg,
        alignment: Alignment.center,
        child: Text(
          code,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.06 : 0.24),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipOval(child: inner),
    );
  }
}

class _VectorFlagPainter extends CustomPainter {
  final String code;

  const _VectorFlagPainter(this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    switch (code) {
      case 'US':
        _paintUs(canvas, w, h);
      case 'HK':
        _paintHk(canvas, w, h);
      case 'JP':
        _paintJp(canvas, w, h);
      case 'SG':
        _paintSg(canvas, w, h);
      case 'KR':
        _paintKr(canvas, w, h);
      case 'TW':
        _paintTw(canvas, w, h);
      case 'GB':
        _paintUnionJack(canvas, Rect.fromLTWH(0, 0, w, h));
      case 'DE':
        _paintHorizontalStripes(canvas, w, h, const [
          Color(0xFF111827),
          Color(0xFFDD0000),
          Color(0xFFFFCE00),
        ]);
      case 'FR':
        _paintVerticalStripes(canvas, w, h, const [
          Color(0xFF002395),
          Colors.white,
          Color(0xFFED2939),
        ]);
      case 'CA':
        _paintCa(canvas, w, h);
      case 'AU':
        _paintAu(canvas, w, h);
      case 'RU':
        _paintHorizontalStripes(canvas, w, h, const [
          Colors.white,
          Color(0xFF0039A6),
          Color(0xFFD52B1E),
        ]);
      case 'IN':
        _paintIn(canvas, w, h);
      case 'VN':
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = const Color(0xFFDA251D),
        );
        _drawStar(
          canvas,
          Offset(w * 0.5, h * 0.5),
          w * 0.27,
          Paint()..color = const Color(0xFFFFFF00),
        );
      case 'NL':
        _paintHorizontalStripes(canvas, w, h, const [
          Color(0xFFAE1C28),
          Colors.white,
          Color(0xFF21468B),
        ]);
      case 'CH':
        _paintCh(canvas, w, h);
      case 'TR':
        _paintTr(canvas, w, h);
      case 'MY':
        _paintMy(canvas, w, h);
      case 'TH':
        _paintTh(canvas, w, h);
      case 'ID':
        _paintHorizontalStripes(canvas, w, h, const [
          Color(0xFFCE1126),
          Colors.white,
        ]);
      case 'PH':
        _paintPh(canvas, w, h);
      case 'BR':
        _paintBr(canvas, w, h);
      case 'AE':
        _paintAe(canvas, w, h);
      case 'IT':
        _paintVerticalStripes(canvas, w, h, const [
          Color(0xFF009246),
          Colors.white,
          Color(0xFFCE2B37),
        ]);
      case 'ES':
        _paintEs(canvas, w, h);
      case 'SE':
        _paintSe(canvas, w, h);
      case 'PL':
        _paintHorizontalStripes(canvas, w, h, const [
          Colors.white,
          Color(0xFFDC143C),
        ]);
      case 'UA':
        _paintHorizontalStripes(canvas, w, h, const [
          Color(0xFF0057B7),
          Color(0xFFFFD700),
        ]);
      case 'CN':
        _paintCn(canvas, w, h);
      case 'BD':
        _paintBd(canvas, w, h);
      case 'PK':
        _paintPk(canvas, w, h);
      case 'NO':
        _paintNordicCross(
          canvas,
          w,
          h,
          const Color(0xFFBA0C2F),
          Colors.white,
          innerCross: const Color(0xFF00205B),
        );
      case 'FI':
        _paintNordicCross(
          canvas,
          w,
          h,
          Colors.white,
          const Color(0xFF002F6C),
        );
      case 'DK':
        _paintNordicCross(
          canvas,
          w,
          h,
          const Color(0xFFC8102E),
          Colors.white,
        );
      case 'AT':
        _paintHorizontalStripes(canvas, w, h, const [
          Color(0xFFED2939),
          Colors.white,
          Color(0xFFED2939),
        ]);
      case 'BE':
        _paintVerticalStripes(canvas, w, h, const [
          Color(0xFF111827),
          Color(0xFFFDDA24),
          Color(0xFFEF3340),
        ]);
      case 'IE':
        _paintVerticalStripes(canvas, w, h, const [
          Color(0xFF169B62),
          Colors.white,
          Color(0xFFFF883E),
        ]);
      case 'RO':
        _paintVerticalStripes(canvas, w, h, const [
          Color(0xFF002B7F),
          Color(0xFFFCD116),
          Color(0xFFCE1126),
        ]);
      case 'CZ':
        _paintCz(canvas, w, h);
      case 'MX':
        _paintVerticalStripes(canvas, w, h, const [
          Color(0xFF006847),
          Colors.white,
          Color(0xFFCE1126),
        ]);
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.5),
          w * 0.08,
          Paint()..color = const Color(0xFF8C6239),
        );
      case 'AR':
        _paintAr(canvas, w, h);
      case 'ZA':
        _paintZa(canvas, w, h);
      case 'NZ':
        _paintNz(canvas, w, h);
    }
  }

  void _paintHorizontalStripes(
    Canvas canvas,
    double w,
    double h,
    List<Color> colors,
  ) {
    final stripeH = h / colors.length;
    for (var i = 0; i < colors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * stripeH, w, stripeH + 0.5),
        Paint()..color = colors[i],
      );
    }
  }

  void _paintVerticalStripes(
    Canvas canvas,
    double w,
    double h,
    List<Color> colors,
  ) {
    final stripeW = w / colors.length;
    for (var i = 0; i < colors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * stripeW, 0, stripeW + 0.5, h),
        Paint()..color = colors[i],
      );
    }
  }

  void _paintUs(Canvas canvas, double w, double h) {
    const red = Color(0xFFB22234);
    const navy = Color(0xFF3C3B6E);
    const stripes = 11;
    final stripeH = h / stripes;
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * stripeH, w, stripeH + 0.5),
        Paint()..color = i.isEven ? red : Colors.white,
      );
    }
    final cantonW = w * 0.48;
    final cantonH = stripeH * 6;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, cantonW, cantonH),
      Paint()..color = navy,
    );
    final starPaint = Paint()..color = Colors.white;
    for (var row = 0; row < 3; row++) {
      final cols = row.isEven ? 3 : 2;
      for (var col = 0; col < cols; col++) {
        final x = cantonW * ((col + 1) / (cols + 1));
        final y = cantonH * ((row + 1) / 4);
        canvas.drawCircle(Offset(x, y), w * 0.028, starPaint);
      }
    }
  }

  void _paintJp(Canvas canvas, double w, double h) {
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.27,
      Paint()..color = const Color(0xFFBC002D),
    );
  }

  void _paintHk(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFDE2910),
    );
    final white = Paint()..color = Colors.white;
    final center = Offset(w * 0.5, h * 0.5);
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / 5);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -h * 0.16),
          width: w * 0.16,
          height: h * 0.24,
        ),
        white,
      );
      canvas.restore();
    }
    canvas.drawCircle(center, w * 0.045, Paint()..color = const Color(0xFFDE2910));
  }

  void _paintSg(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Color(0xFFEF3340),
      Colors.white,
    ]);
    final white = Paint()..color = Colors.white;
    final red = Paint()..color = const Color(0xFFEF3340);
    final crescentCenter = Offset(w * 0.29, h * 0.26);
    canvas.drawCircle(crescentCenter, w * 0.13, white);
    canvas.drawCircle(
      Offset(crescentCenter.dx + w * 0.05, crescentCenter.dy),
      w * 0.11,
      red,
    );
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / 5);
      final sx = w * 0.37 + math.cos(a) * w * 0.095;
      final sy = h * 0.26 + math.sin(a) * h * 0.095;
      canvas.drawCircle(Offset(sx, sy), w * 0.022, white);
    }
  }

  void _paintKr(Canvas canvas, double w, double h) {
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.white);
    final center = Offset(w * 0.5, h * 0.5);
    final r = w * 0.22;
    final red = Paint()..color = const Color(0xFFCD2E3A);
    final blue = Paint()..color = const Color(0xFF0047A0);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 6);
    canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), math.pi, math.pi, true, red);
    canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), 0, math.pi, true, blue);
    canvas.drawCircle(Offset(-r / 2, 0), r / 2, red);
    canvas.drawCircle(Offset(r / 2, 0), r / 2, blue);
    canvas.restore();

    final barPaint = Paint()
      ..color = const Color(0xFF111827)
      ..strokeWidth = math.max(1.5, w * 0.045)
      ..strokeCap = StrokeCap.butt;
    void drawCornerBars(double dx, double dy, double angle) {
      canvas.save();
      canvas.translate(w * dx, h * dy);
      canvas.rotate(angle);
      for (var i = -1; i <= 1; i++) {
        final y = i * w * 0.075;
        canvas.drawLine(Offset(-w * 0.09, y), Offset(w * 0.09, y), barPaint);
      }
      canvas.restore();
    }

    drawCornerBars(0.24, 0.24, -math.pi / 4);
    drawCornerBars(0.76, 0.24, math.pi / 4);
    drawCornerBars(0.24, 0.76, math.pi / 4);
    drawCornerBars(0.76, 0.76, -math.pi / 4);
  }

  void _paintTw(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFFE0000),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.52, h * 0.52),
      Paint()..color = const Color(0xFF000095),
    );
    final sunCenter = Offset(w * 0.30, h * 0.30);
    final white = Paint()..color = Colors.white;
    for (var i = 0; i < 12; i++) {
      final a = i * (2 * math.pi / 12);
      final p = Path()
        ..moveTo(
          sunCenter.dx + math.cos(a - 0.14) * w * 0.08,
          sunCenter.dy + math.sin(a - 0.14) * w * 0.08,
        )
        ..lineTo(
          sunCenter.dx + math.cos(a) * w * 0.145,
          sunCenter.dy + math.sin(a) * w * 0.145,
        )
        ..lineTo(
          sunCenter.dx + math.cos(a + 0.14) * w * 0.08,
          sunCenter.dy + math.sin(a + 0.14) * w * 0.08,
        )
        ..close();
      canvas.drawPath(p, white);
    }
    canvas.drawCircle(
      sunCenter,
      w * 0.072,
      Paint()..color = const Color(0xFF000095),
    );
    canvas.drawCircle(sunCenter, w * 0.056, white);
  }

  void _paintUnionJack(Canvas canvas, Rect rect) {
    final w = rect.width;
    final h = rect.height;
    final cx = rect.left + w / 2;
    final cy = rect.top + h / 2;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawRect(rect, Paint()..color = const Color(0xFF012169));

    final whiteDiag = Paint()
      ..color = Colors.white
      ..strokeWidth = h * 0.18;
    final redDiag = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = h * 0.08;
    canvas.drawLine(rect.topLeft, rect.bottomRight, whiteDiag);
    canvas.drawLine(rect.topRight, rect.bottomLeft, whiteDiag);
    canvas.drawLine(rect.topLeft, rect.bottomRight, redDiag);
    canvas.drawLine(rect.topRight, rect.bottomLeft, redDiag);

    final whiteCross = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h * 0.28),
      whiteCross,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: w * 0.28, height: h),
      whiteCross,
    );
    final redCross = Paint()..color = const Color(0xFFC8102E);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h * 0.16),
      redCross,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: w * 0.16, height: h),
      redCross,
    );
    canvas.restore();
  }

  void _paintCa(Canvas canvas, double w, double h) {
    const red = Color(0xFFD80621);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(0, 0, w * 0.24, h), Paint()..color = red);
    canvas.drawRect(Rect.fromLTWH(w * 0.76, 0, w * 0.24, h), Paint()..color = red);
    final leaf = Path()
      ..moveTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.56, h * 0.36)
      ..lineTo(w * 0.68, h * 0.34)
      ..lineTo(w * 0.63, h * 0.46)
      ..lineTo(w * 0.71, h * 0.54)
      ..lineTo(w * 0.56, h * 0.60)
      ..lineTo(w * 0.53, h * 0.75)
      ..lineTo(w * 0.47, h * 0.75)
      ..lineTo(w * 0.44, h * 0.60)
      ..lineTo(w * 0.29, h * 0.54)
      ..lineTo(w * 0.37, h * 0.46)
      ..lineTo(w * 0.32, h * 0.34)
      ..lineTo(w * 0.44, h * 0.36)
      ..close();
    canvas.drawPath(leaf, Paint()..color = red);
  }

  void _paintAu(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF00008B),
    );
    _paintUnionJack(canvas, Rect.fromLTWH(0, 0, w * 0.52, h * 0.52));
    final white = Paint()..color = Colors.white;
    _drawStar(canvas, Offset(w * 0.28, h * 0.72), w * 0.11, white);
    _drawStar(canvas, Offset(w * 0.74, h * 0.28), w * 0.06, white);
    _drawStar(canvas, Offset(w * 0.83, h * 0.46), w * 0.05, white);
    _drawStar(canvas, Offset(w * 0.65, h * 0.50), w * 0.05, white);
    _drawStar(canvas, Offset(w * 0.74, h * 0.74), w * 0.06, white);
  }

  void _paintIn(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Color(0xFFFF9933),
      Colors.white,
      Color(0xFF138808),
    ]);
    final center = Offset(w * 0.5, h * 0.5);
    final chakra = Paint()
      ..color = const Color(0xFF000080)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.032);
    final r = h * 0.125;
    canvas.drawCircle(center, r, chakra);
    for (var i = 0; i < 8; i++) {
      final a = i * (2 * math.pi / 8);
      canvas.drawLine(
        center,
        Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r),
        chakra..strokeWidth = 1.0,
      );
    }
  }

  void _paintCh(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFD52B1E),
    );
    final white = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: w * 0.56, height: h * 0.18),
      white,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: w * 0.18, height: h * 0.56),
      white,
    );
  }

  void _paintTr(Canvas canvas, double w, double h) {
    const red = Color(0xFFE30A17);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = red);
    final white = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.39, h * 0.5), w * 0.21, white);
    canvas.drawCircle(Offset(w * 0.44, h * 0.5), w * 0.17, Paint()..color = red);
    _drawStar(canvas, Offset(w * 0.65, h * 0.5), w * 0.09, white);
  }

  void _paintMy(Canvas canvas, double w, double h) {
    const red = Color(0xFFCC0001);
    const stripes = 10;
    final stripeH = h / stripes;
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * stripeH, w, stripeH + 0.5),
        Paint()..color = i.isEven ? red : Colors.white,
      );
    }
    const navy = Color(0xFF010066);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.54, stripeH * 6),
      Paint()..color = navy,
    );
    final gold = Paint()..color = const Color(0xFFFFCC00);
    canvas.drawCircle(Offset(w * 0.28, h * 0.30), w * 0.13, gold);
    canvas.drawCircle(Offset(w * 0.32, h * 0.30), w * 0.105, Paint()..color = navy);
    _drawStar(canvas, Offset(w * 0.39, h * 0.30), w * 0.06, gold);
  }

  void _paintTh(Canvas canvas, double w, double h) {
    const red = Color(0xFFA51931);
    const navy = Color(0xFF2D2A4A);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h / 6 + 0.5), Paint()..color = red);
    canvas.drawRect(Rect.fromLTWH(0, h / 6, w, h / 6 + 0.5), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(0, h * 2 / 6, w, h * 2 / 6 + 0.5), Paint()..color = navy);
    canvas.drawRect(Rect.fromLTWH(0, h * 4 / 6, w, h / 6 + 0.5), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(0, h * 5 / 6, w, h / 6 + 0.5), Paint()..color = red);
  }

  void _paintPh(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Color(0xFF0038A8),
      Color(0xFFCE1126),
    ]);
    final triangle = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.52, h * 0.5)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(triangle, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(w * 0.24, h * 0.5),
      w * 0.09,
      Paint()..color = const Color(0xFFFCD116),
    );
  }

  void _paintBr(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF009C3B),
    );
    final diamond = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.86, h * 0.5)
      ..lineTo(w * 0.5, h * 0.86)
      ..lineTo(w * 0.14, h * 0.5)
      ..close();
    canvas.drawPath(diamond, Paint()..color = const Color(0xFFFFDF00));
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.19,
      Paint()..color = const Color(0xFF002776),
    );
  }

  void _paintAe(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Color(0xFF00732F),
      Colors.white,
      Colors.black,
    ]);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.30, h),
      Paint()..color = const Color(0xFFFF0000),
    );
  }

  void _paintEs(Canvas canvas, double w, double h) {
    const red = Color(0xFFAA151B);
    const gold = Color(0xFFF1BF00);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.25), Paint()..color = red);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.25, w, h * 0.50), Paint()..color = gold);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.75, w, h * 0.25), Paint()..color = red);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.35, h * 0.5), width: w * 0.16, height: h * 0.22),
      Paint()..color = red.withValues(alpha: 0.75),
    );
  }

  void _paintSe(Canvas canvas, double w, double h) {
    _paintNordicCross(
      canvas,
      w,
      h,
      const Color(0xFF006AA7),
      const Color(0xFFFECC02),
    );
  }

  void _paintNordicCross(
    Canvas canvas,
    double w,
    double h,
    Color bg,
    Color cross, {
    Color? innerCross,
  }) {
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = bg);
    final crossPaint = Paint()..color = cross;
    canvas.drawRect(Rect.fromLTWH(w * 0.28, 0, w * 0.18, h), crossPaint);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.41, w, h * 0.18), crossPaint);
    if (innerCross != null) {
      final innerPaint = Paint()..color = innerCross;
      canvas.drawRect(Rect.fromLTWH(w * 0.32, 0, w * 0.10, h), innerPaint);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.45, w, h * 0.10), innerPaint);
    }
  }

  void _paintBd(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF006A4E),
    );
    canvas.drawCircle(
      Offset(w * 0.45, h * 0.50),
      w * 0.27,
      Paint()..color = const Color(0xFFF42A41),
    );
  }

  void _paintPk(Canvas canvas, double w, double h) {
    const green = Color(0xFF01411C);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = green);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.25, h),
      Paint()..color = Colors.white,
    );
    final white = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.60, h * 0.50), w * 0.21, white);
    canvas.drawCircle(
      Offset(w * 0.66, h * 0.45),
      w * 0.17,
      Paint()..color = green,
    );
    _drawStar(canvas, Offset(w * 0.69, h * 0.37), w * 0.08, white);
  }

  void _paintCz(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Colors.white,
      Color(0xFFD7141A),
    ]);
    final triangle = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.52, h * 0.5)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(triangle, Paint()..color = const Color(0xFF11457E));
  }

  void _paintAr(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Color(0xFF74ACDF),
      Colors.white,
      Color(0xFF74ACDF),
    ]);
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.11,
      Paint()..color = const Color(0xFFF6B40E),
    );
  }

  void _paintZa(Canvas canvas, double w, double h) {
    _paintHorizontalStripes(canvas, w, h, const [
      Color(0xFFE03C31),
      Color(0xFF001489),
    ]);
    final yShape = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.52, h * 0.5)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.1)
        ..lineTo(w * 0.46, h * 0.5)
        ..lineTo(w, h * 0.5)
        ..lineTo(w, h * 0.38)
        ..lineTo(w * 0.52, h * 0.38)
        ..lineTo(w * 0.12, 0)
        ..lineTo(0, 0)
        ..close(),
      Paint()..color = const Color(0xFF007749),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.45, h * 0.38, w * 0.55, h * 0.24),
      Paint()..color = const Color(0xFF007749),
    );
    canvas.drawPath(yShape, Paint()..color = const Color(0xFF007749));
    final inner = Path()
      ..moveTo(0, h * 0.18)
      ..lineTo(w * 0.34, h * 0.5)
      ..lineTo(0, h * 0.82)
      ..close();
    canvas.drawPath(inner, Paint()..color = const Color(0xFF111827));
  }

  void _paintNz(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF012169),
    );
    _paintUnionJack(canvas, Rect.fromLTWH(0, 0, w * 0.52, h * 0.52));
    final redStar = Paint()..color = const Color(0xFFC8102E);
    _drawStar(canvas, Offset(w * 0.74, h * 0.24), w * 0.06, redStar);
    _drawStar(canvas, Offset(w * 0.84, h * 0.45), w * 0.06, redStar);
    _drawStar(canvas, Offset(w * 0.64, h * 0.49), w * 0.055, redStar);
    _drawStar(canvas, Offset(w * 0.74, h * 0.76), w * 0.07, redStar);
  }

  void _paintCn(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFDE2910),
    );
    final gold = Paint()..color = const Color(0xFFFFDE00);
    _drawStar(canvas, Offset(w * 0.28, h * 0.32), w * 0.11, gold);
    _drawStar(canvas, Offset(w * 0.45, h * 0.18), w * 0.04, gold);
    _drawStar(canvas, Offset(w * 0.52, h * 0.28), w * 0.04, gold);
    _drawStar(canvas, Offset(w * 0.52, h * 0.41), w * 0.04, gold);
    _drawStar(canvas, Offset(w * 0.45, h * 0.50), w * 0.04, gold);
  }

  void _drawStar(Canvas canvas, Offset center, double outerR, Paint paint) {
    final innerR = outerR * 0.4;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = -math.pi / 2 + i * (math.pi / 5);
      final x = center.dx + math.cos(angle) * r;
      final y = center.dy + math.sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _VectorFlagPainter oldDelegate) =>
      oldDelegate.code != code;
}
