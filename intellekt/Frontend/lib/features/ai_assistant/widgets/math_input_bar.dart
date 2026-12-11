import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/math_text.dart';

/// A LaTeX snippet the student can insert. [cursorOffset] is where the caret
/// lands, measured from the start of the snippet.
class _Snippet {
  const _Snippet(this.label, this.latex, this.cursorOffset);

  /// What the key shows (rendered as maths).
  final String label;
  final String latex;
  final int cursorOffset;
}

const _snippets = <_Snippet>[
  _Snippet(r'\frac{a}{b}', r'\frac{}{}', 6),
  _Snippet(r'x^{n}', r'^{}', 2),
  _Snippet(r'x_{n}', r'_{}', 2),
  _Snippet(r'\sqrt{x}', r'\sqrt{}', 6),
  _Snippet(r'\int', r'\int_{}^{} \,dx', 6),
  _Snippet(r'\iint', r'\iint_{R} \,dA', 10),
  _Snippet(r'\frac{d}{dx}', r'\frac{d}{dx}', 12),
  _Snippet(r'\partial', r'\frac{\partial }{\partial x}', 15),
  _Snippet(r'\lim', r'\lim_{x \to }', 12),
  _Snippet(r'\sum', r'\sum_{n=1}^{\infty}', 19),
  _Snippet(r'\mathcal{L}', r'\mathcal{L}\{\}', 13),
  _Snippet(r'\nabla', r'\nabla ', 7),
  _Snippet(r'\vec{v}', r'\vec{}', 5),
  _Snippet(r'\begin{bmatrix} a \end{bmatrix}', r'\begin{bmatrix}  &  \\  &  \end{bmatrix}', 16),
  _Snippet(r'e^{x}', r'e^{}', 3),
  _Snippet(r'\sin', r'\sin ', 5),
  _Snippet(r'\cos', r'\cos ', 5),
  _Snippet(r'\ln', r'\ln ', 4),
  _Snippet(r'\pi', r'\pi', 3),
  _Snippet(r'\theta', r'\theta', 6),
  _Snippet(r'\infty', r'\infty', 6),
];

/// Chat input with a maths keyboard and live preview.
///
/// Students type normal text and wrap maths in `$...$`. The "f(x)" toggle
/// opens a row of LaTeX snippets; inserting one outside `$...$` wraps it
/// automatically. A preview renders what will be sent.
class MathInputBar extends StatefulWidget {
  const MathInputBar({
    super.key,
    required this.onSend,
    required this.enabled,
    this.hint = 'Ask a question or type an equation…',
  });

  final ValueChanged<String> onSend;
  final bool enabled;
  final String hint;

  @override
  State<MathInputBar> createState() => _MathInputBarState();
}

class _MathInputBarState extends State<MathInputBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showKeys = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _insideMath(String text, int offset) {
    final before = text.substring(0, offset.clamp(0, text.length));
    final unescaped = before.replaceAll(r'\$', '');
    return '\$'.allMatches(unescaped).length.isOdd;
  }

  void _insert(_Snippet snippet) {
    final value = _controller.value;
    final text = value.text;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: text.length);

    final wrap = !_insideMath(text, selection.start);
    final insertion = wrap ? '\$${snippet.latex}\$' : snippet.latex;
    final caret = selection.start + snippet.cursorOffset + (wrap ? 1 : 0);

    final newText = text.replaceRange(selection.start, selection.end, insertion);
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
          offset: caret.clamp(0, newText.length)),
    );
    _focusNode.requestFocus();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = _controller.text;
    final showPreview = MathParser.containsMath(text);
    final canSend = widget.enabled && text.trim().isNotEmpty;

    return Material(
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                child: showPreview
                    ? Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.5),
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Preview', style: theme.textTheme.labelSmall),
                            const SizedBox(height: 4),
                            MathText(text, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                child: _showKeys
                    ? SizedBox(
                        height: 48,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _snippets.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6),
                          itemBuilder: (context, i) => _MathKey(
                            snippet: _snippets[i],
                            onTap: () => _insert(_snippets[i]),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              if (_showKeys) const SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: _showKeys ? 'Hide maths keys' : 'Maths keys',
                    isSelected: _showKeys,
                    style: IconButton.styleFrom(
                      backgroundColor:
                          _showKeys ? scheme.primaryContainer : null,
                    ),
                    onPressed: () => setState(() => _showKeys = !_showKeys),
                    icon: Icon(Icons.functions_rounded,
                        color: _showKeys
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        filled: true,
                        fillColor: scheme.surfaceContainer,
                        border: const OutlineInputBorder(
                          borderRadius: AppRadius.lgAll,
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: AppRadius.lgAll,
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.lgAll,
                          borderSide:
                              BorderSide(color: scheme.primary, width: 1.4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedScale(
                    scale: canSend ? 1 : 0.92,
                    duration: const Duration(milliseconds: 150),
                    child: IconButton.filled(
                      tooltip: 'Send',
                      onPressed: canSend ? _send : null,
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MathKey extends StatelessWidget {
  const _MathKey({required this.snippet, required this.onTap});

  final _Snippet snippet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: AppRadius.smAll,
      child: InkWell(
        borderRadius: AppRadius.smAll,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: MathView(
            snippet.label,
            display: false,
            style: Theme.of(context).textTheme.bodyMedium,
            scale: 0.9,
          ),
        ),
      ),
    );
  }
}
