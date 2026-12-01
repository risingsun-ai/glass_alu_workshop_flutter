import 'dart:ui' show Offset;

/// A single parsed CNC G-code instruction with resolved modal coordinates
/// in machine millimeters for synchronized terminal & CAD toolpath playback.
class ParsedGcodeLine {
  const ParsedGcodeLine({
    required this.index,
    required this.raw,
    required this.command,
    required this.params,
    this.comment,
    this.isRapid = false,
    this.isCut = false,
    this.startMm,
    this.endMm,
  });

  final int index;
  final String raw;
  final String command;
  final String params;
  final String? comment;
  final bool isRapid;
  final bool isCut;
  final Offset? startMm;
  final Offset? endMm;

  bool get hasMotion => startMm != null && endMm != null && startMm != endMm;
}

/// Parses raw CNC G-code text into [ParsedGcodeLine]s while tracking modal
/// G00/G01 motion and X/Y coordinates in millimeters.
List<ParsedGcodeLine> parseCncGcode(String rawGcode) {
  if (rawGcode.trim().isEmpty) return const [];

  final lines = rawGcode.split(RegExp(r'\r?\n'));
  final result = <ParsedGcodeLine>[];

  double curX = 0.0;
  double curY = 0.0;
  String modalMove = 'G00';

  final parenCommentRe = RegExp(r'\(([^)]*)\)');
  final xRe = RegExp(r'X(-?\d+(?:\.\d+)?)', caseSensitive: false);
  final yRe = RegExp(r'Y(-?\d+(?:\.\d+)?)', caseSensitive: false);
  final gMoveRe = RegExp(r'\bG0*([01])\b', caseSensitive: false);
  final nBlockRe = RegExp(r'^(N\d+)\s+(.*)$', caseSensitive: false);

  for (final rawLine in lines) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty) continue;

    String? comment;
    String codePart = trimmed;

    final semiIdx = codePart.indexOf(';');
    if (semiIdx >= 0) {
      comment = codePart.substring(semiIdx + 1).trim();
      codePart = codePart.substring(0, semiIdx).trim();
    } else {
      final parenMatch = parenCommentRe.firstMatch(codePart);
      if (parenMatch != null) {
        comment = '(${parenMatch.group(1)})';
        codePart = codePart.replaceFirst(parenCommentRe, '').trim();
      }
    }

    final gMatch = gMoveRe.firstMatch(codePart);
    if (gMatch != null) {
      modalMove = gMatch.group(1) == '1' ? 'G01' : 'G00';
    }

    final xMatch = xRe.firstMatch(codePart);
    final yMatch = yRe.firstMatch(codePart);
    final hasXY = xMatch != null || yMatch != null;

    final prevPos = Offset(curX, curY);
    if (xMatch != null) {
      curX = double.tryParse(xMatch.group(1)!) ?? curX;
    }
    if (yMatch != null) {
      curY = double.tryParse(yMatch.group(1)!) ?? curY;
    }
    final nextPos = Offset(curX, curY);

    String command;
    String params;
    final nMatch = nBlockRe.firstMatch(codePart);
    if (nMatch != null) {
      command = nMatch.group(1)!.toUpperCase();
      params = nMatch.group(2)!.trim();
    } else {
      final parts = codePart.split(RegExp(r'\s+'));
      command = parts.isNotEmpty && parts.first.isNotEmpty
          ? parts.first
          : 'L${result.length + 1}';
      params = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }

    result.add(
      ParsedGcodeLine(
        index: result.length,
        raw: trimmed,
        command: command,
        params: params,
        comment: comment,
        isRapid: hasXY && modalMove == 'G00',
        isCut: hasXY && modalMove == 'G01',
        startMm: hasXY ? prevPos : null,
        endMm: hasXY ? nextPos : null,
      ),
    );
  }

  return result;
}
