import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/theme.dart';
import '../../application/wallet_wizard_controller.dart';

class WalletWizardTile extends StatefulWidget {
  const WalletWizardTile({
    super.key,
    required this.row,
    required this.onToggle,
    required this.onBalanceChanged,
  });

  final WalletWizardRow row;
  final ValueChanged<bool> onToggle;
  final ValueChanged<String> onBalanceChanged;

  @override
  State<WalletWizardTile> createState() => _WalletWizardTileState();
}

class _WalletWizardTileState extends State<WalletWizardTile> {
  late final TextEditingController _balanceController;

  @override
  void initState() {
    super.initState();
    _balanceController = TextEditingController(text: widget.row.balanceText);
  }

  @override
  void didUpdateWidget(covariant WalletWizardTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.row.balanceText != _balanceController.text) {
      _balanceController.text = widget.row.balanceText;
    }
  }

  @override
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final preset = widget.row.preset;
    final swatch = Color(preset.colorValue);

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(
          color: widget.row.isActive
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: widget.row.isActive ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.lg,
          vertical: tokens.spacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: swatch.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
              ),
              child: Icon(preset.icon, color: swatch),
            ),
            SizedBox(width: tokens.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(preset.name, style: theme.textTheme.titleMedium),
                  if (widget.row.isActive) ...[
                    SizedBox(height: tokens.spacing.xs),
                    TextField(
                      controller: _balanceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: widget.onBalanceChanged,
                      decoration: InputDecoration(
                        prefixText: 'Rp ',
                        hintText: 'Saldo awal (opsional)',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: tokens.spacing.md,
                          vertical: tokens.spacing.sm,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            Switch(
              value: widget.row.isActive,
              onChanged: widget.onToggle,
            ),
          ],
        ),
      ),
    );
  }
}
