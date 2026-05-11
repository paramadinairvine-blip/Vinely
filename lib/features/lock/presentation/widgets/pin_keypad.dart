import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final entries = <_KeyEntry>[
      for (var i = 1; i <= 9; i++) _KeyEntry.digit(i),
      const _KeyEntry.blank(),
      _KeyEntry.digit(0),
      const _KeyEntry.backspace(),
    ];
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: tokens.spacing.md,
      crossAxisSpacing: tokens.spacing.md,
      childAspectRatio: 1.5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: entries
          .map((e) => _KeypadButton(entry: e, enabled: enabled, onDigit: onDigit, onBackspace: onBackspace))
          .toList(growable: false),
    );
  }
}

class _KeyEntry {
  const _KeyEntry.digit(this.digit)
      : isBlank = false,
        isBackspace = false;
  const _KeyEntry.blank()
      : digit = -1,
        isBlank = true,
        isBackspace = false;
  const _KeyEntry.backspace()
      : digit = -1,
        isBlank = false,
        isBackspace = true;

  final int digit;
  final bool isBlank;
  final bool isBackspace;
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.entry,
    required this.enabled,
    required this.onDigit,
    required this.onBackspace,
  });

  final _KeyEntry entry;
  final bool enabled;
  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;

    if (entry.isBlank) {
      return const SizedBox.shrink();
    }

    final isBackspace = entry.isBackspace;

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        onTap: enabled
            ? () {
                if (isBackspace) {
                  onBackspace();
                } else {
                  onDigit(entry.digit);
                }
              }
            : null,
        child: Center(
          child: isBackspace
              ? Icon(
                  Icons.backspace_outlined,
                  size: 24,
                  color: enabled ? theme.colorScheme.onSurface : theme.colorScheme.outline,
                )
              : Text(
                  '${entry.digit}',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: enabled ? theme.colorScheme.onSurface : theme.colorScheme.outline,
                  ),
                ),
        ),
      ),
    );
  }
}

class PinDotsRow extends StatelessWidget {
  const PinDotsRow({
    super.key,
    required this.filled,
    this.length = 6,
    this.hasError = false,
  });

  final int filled;
  final int length;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final activeColor = hasError ? colorScheme.error : colorScheme.primary;
    final inactiveColor = colorScheme.outlineVariant;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(length, (i) {
        final isFilled = i < filled;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xs),
          child: AnimatedContainer(
            duration: tokens.motion.standard,
            curve: tokens.motion.enterCurve,
            width: isFilled ? 14 : 12,
            height: isFilled ? 14 : 12,
            decoration: BoxDecoration(
              color: isFilled ? activeColor : Colors.transparent,
              border: Border.all(color: isFilled ? activeColor : inactiveColor, width: 1.5),
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}
