import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/app_database_provider.dart';
import '../../categories/presentation/category_list_screen.dart';
import '../../export/presentation/export_screen.dart';
import '../../lock/application/app_lock_state.dart';
import '../../lock/presentation/pin_setup_screen.dart';
import '../../notifications/presentation/notification_settings_screen.dart';
import '../../pockets/presentation/pocket_list_screen.dart';
import '../../privacy/data/data_wiper.dart';
import '../../tags/presentation/tag_list_screen.dart';
import '../../transfers/presentation/transfer_screen.dart';
import '../../wallets/application/wallet_wizard_controller.dart';
import '../../wallets/presentation/wallet_list_screen.dart';
import '../application/biometric_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final biometricAsync = ref.watch(biometricSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.spacing.lg),
          children: [
            _SectionLabel('Wallet'),
            _SettingsTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Daftar wallet',
              subtitle: 'Tambah, edit, hapus wallet',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WalletListScreen()),
              ),
            ),
            _SettingsTile(
              icon: Icons.swap_horiz_outlined,
              title: 'Transfer antar wallet',
              subtitle: 'Pindah saldo tanpa double-count',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TransferScreen()),
              ),
            ),
            _SettingsTile(
              icon: Icons.savings_outlined,
              title: 'Kantong',
              subtitle: 'Alokasi virtual untuk goal (dana darurat, liburan, dll)',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PocketListScreen()),
              ),
            ),
            SizedBox(height: tokens.spacing.lg),
            _SectionLabel('Organisasi'),
            _SettingsTile(
              icon: Icons.category_outlined,
              title: 'Kategori',
              subtitle: '9 default Indonesia + custom',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CategoryListScreen()),
              ),
            ),
            _SettingsTile(
              icon: Icons.label_outline,
              title: 'Tag',
              subtitle: 'Label lintas-kategori',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TagListScreen()),
              ),
            ),
            SizedBox(height: tokens.spacing.lg),
            _SectionLabel('Keamanan'),
            _SettingsTile(
              icon: Icons.password_outlined,
              title: 'Ubah PIN',
              subtitle: 'Buat PIN 6 digit baru',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PinSetupScreen()),
              ),
            ),
            biometricAsync.maybeWhen(
              data: (settings) => _SettingsSwitchTile(
                icon: Icons.fingerprint_outlined,
                title: 'Pakai sidik jari',
                subtitle: 'Buka aplikasi dengan biometrik (jika didukung)',
                value: settings.isEnabled,
                onChanged: (v) async {
                  await settings.setEnabled(v);
                  ref.invalidate(biometricSettingsProvider);
                },
              ),
              orElse: () => const SizedBox.shrink(),
            ),
            _SettingsTile(
              icon: Icons.lock_reset_outlined,
              iconColor: theme.colorScheme.error,
              title: 'Reset PIN & hapus data lokal',
              subtitle: 'PIN dan flag onboarding di-reset.',
              onTap: () => _confirmReset(context, ref),
            ),
            SizedBox(height: tokens.spacing.lg),
            _SectionLabel('Notifikasi'),
            _SettingsTile(
              icon: Icons.notifications_outlined,
              title: 'Pengaturan notifikasi',
              subtitle: 'Pengingat harian, ringkasan, quiet hours',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NotificationSettingsScreen()),
              ),
            ),
            SizedBox(height: tokens.spacing.lg),
            _SectionLabel('Data'),
            _SettingsTile(
              icon: Icons.save_alt_outlined,
              title: 'Export CSV',
              subtitle: 'Semua transaksi → file CSV',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ExportScreen()),
              ),
            ),
            _SettingsTile(
              icon: Icons.delete_forever_outlined,
              iconColor: theme.colorScheme.error,
              title: 'Hapus semua data lokal',
              subtitle: 'Database + PIN + preferences — UU PDP delete-my-data',
              onTap: () => _confirmWipe(context, ref),
            ),
            SizedBox(height: tokens.spacing.lg),
            _SectionLabel('Tentang'),
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'Vinely',
              subtitle: 'Personal finance tracker · v0.1.0',
              onTap: null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Tindakan ini menghapus seluruh transaksi, wallet, kategori, tag, '
          'PIN, dan preferences. Tidak bisa diundo. (UU PDP compliance)',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus semua',
                style: TextStyle(color: theme.colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final db = ref.read(appDatabaseProvider);
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await DataWiper(db, prefs).wipeAll();
    ref.invalidate(appDatabaseProvider);
    ref.invalidate(appLockStatusProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua data lokal terhapus. Restart app.')),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset PIN?'),
        content: const Text(
          'PIN, salt, dan flag onboarding akan dihapus. '
          'Database tetap di disk tapi tidak bisa dibuka tanpa PIN lama.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final salt = await ref.read(saltStorageProvider.future);
    await salt.clearAll();
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.remove(kWalletWizardSeenKey);
    ref.invalidate(appLockStatusProvider);
    ref.read(appLockStatusProvider.notifier).markNotSetUp();
  }
}

class _SectionLabel extends StatelessWidget {
  // ignore: unused_element_parameter
  const _SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.sm,
        tokens.spacing.md,
        tokens.spacing.sm,
        tokens.spacing.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Row(
            children: [
              Icon(icon, color: iconColor ?? theme.colorScheme.primary),
              SizedBox(width: tokens.spacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      margin: EdgeInsets.only(top: tokens.spacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          SizedBox(width: tokens.spacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                SizedBox(height: tokens.spacing.xs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
