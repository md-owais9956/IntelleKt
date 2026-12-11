import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// A parsed piece of mixed text/maths content.
@immutable
class MathSegment {
  const MathSegment.text(this.value)
      : isMath = false,
        isDisplay = false;
  const MathSegment.inline(this.value)
      : isMath = true,
        isDisplay = false;
  const MathSegment.display(this.value)
      : isMath = true,
        isDisplay = true;

  final String value;
  final bool isMath;
  final bool isDisplay;

  @override
  bool operator ==(Object other) =>
      other is MathSegment &&
      other.value == value &&
      other.isMath == isMath &&
      other.isDisplay == isDisplay;

  @override
  int get hashCode => Object.hash(value, isMath, isDisplay);

  @override
  String toString() =>
      isDisplay ? '\$\$$value\$\$' : (isMath ? '\$$value\$' : value);
}

/// Splits text with `$inline$` and `$$display$$` LaTeX into segments.
/// A literal dollar sign can be written as `\$`.
abstract final class MathParser {
  static const String _escapedDollar = '\u0000';
  static final RegExp _pattern =
      RegExp(r'\$\$([\s\S]+?)\$\$|\$([^\$\n]+?)\$');

  static List<MathSegment> parse(String input) {
    final source = input.replaceAll(r'\$', _escapedDollar);
    final segments = <MathSegment>[];
    var cursor = 0;
    for (final match in _pattern.allMatches(source)) {
      if (match.start > cursor) {
        segments.add(MathSegment.text(
            _restore(source.substring(cursor, match.start))));
      }
      final display = match.group(1);
      final inline = match.group(2);
      if (display != null) {
        segments.add(MathSegment.display(_restore(display.trim())));
      } else if (inline != null) {
        segments.add(MathSegment.inline(_restore(inline.trim())));
      }
      cursor = match.end;
    }
    if (cursor < source.length) {
      segments.add(MathSegment.text(_restore(source.substring(cursor))));
    }
    return segments;
  }

  static String _restore(String s) => s.replaceAll(_escapedDollar, r'$');

  static bool containsMath(String input) => _pattern.hasMatch(input);
}

/// Renders mixed prose and LaTeX. Inline maths flows with the text; display
/// maths is centred on its own line and scrolls horizontally if wide.
/// Invalid LaTeX falls back to the raw source rather than crashing.
class MathText extends StatelessWidget {
  const MathText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium!;
    if (!MathParser.containsMath(text)) {
      return Text(text, style: baseStyle, textAlign: textAlign);
    }

    final segments = MathParser.parse(text);
    final blocks = <Widget>[];
    var inlineRun = <MathSegment>[];

    void flushInline() {
      if (inlineRun.isEmpty) return;
      final run = inlineRun;
      inlineRun = <MathSegment>[];
      blocks.add(Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            for (final seg in run)
              if (seg.isMath)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: MathView(
                      seg.value,
                      style: baseStyle,
                      display: false,
                    ),
                  ),
                )
              else
                TextSpan(text: seg.value),
          ],
        ),
        textAlign: textAlign,
      ));
    }

    for (final seg in segments) {
      if (seg.isDisplay) {
        flushInline();
        blocks.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: MathBlock(seg.value, style: baseStyle),
        ));
      } else {
        // Skip pure whitespace between display blocks.
        if (!seg.isMath && seg.value.trim().isEmpty && inlineRun.isEmpty) {
          continue;
        }
        inlineRun.add(seg);
      }
    }
    flushInline();

    if (blocks.length == 1) return blocks.first;
    return Column(
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: blocks,
    );
  }
}

/// A single LaTeX expression.
class MathView extends StatelessWidget {
  const MathView(
    this.latex, {
    super.key,
    this.style,
    this.display = true,
    this.scale = 1,
  });

  final String latex;
  final TextStyle? style;
  final bool display;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyLarge!;
    final size = (base.fontSize ?? 15) * (display ? 1.12 : 1.0) * scale;
    return Math.tex(
      latex,
      mathStyle: display ? MathStyle.display : MathStyle.text,
      textStyle: base.copyWith(fontSize: size),
      onErrorFallback: (error) => Text(
        latex,
        style: base.copyWith(
          fontFamily: 'monospace',
          fontSize: (base.fontSize ?? 15) * 0.92,
        ),
      ),
    );
  }
}

/// A display equation, centred and horizontally scrollable.
class MathBlock extends StatelessWidget {
  const MathBlock(
    this.latex, {
    super.key,
    this.style,
    this.alignment = Alignment.center,
  });

  final String latex;
  final TextStyle? style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: MathView(latex, style: style, display: true),
      ),
    );
  }
}
