import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../application/notification_settings.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  NotificationSettingsValue _v = const NotificationSettingsValue();
  NotificationSettings? _settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final async = ref.watch(notificationSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: SafeArea(
        child: async.when(
          data: (s) {
            _settings ??= s;
            _v = s.read();
            return ListView(
              padding: EdgeInsets.all(tokens.spacing.lg),
              children: [
                Text(
                  'Pengaturan ini disimpan secara lokal. Penjadwalan notifikasi '
                  'aktif (flutter_local_notifications) tersedia di session '
                  'device-verification berikutnya — Vinely tetap menghormati '
                  'quiet hours + cap di sisi schedule.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: tokens.spacing.lg),
                _SectionLabel('Pengingat harian'),
                SwitchListTile(
                  title: const Text('Aktifkan pengingat harian'),
                  subtitle: const Text('Bantu ingat catat hari ini'),
                  value: _v.dailyReminderEnabled,
                  onChanged: (v) async {
                    await _settings!.setDailyEnabled(v);
                    setState(() {});
                  },
                ),
                ListTile(
                  title: const Text('Jam pengingat'),
                  subtitle: Text(_v.dailyTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: _v.dailyReminderEnabled ? () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _v.dailyTime,
                    );
                    if (picked != null) {
                      await _settings!.setDailyTime(picked);
                      setState(() {});
                    }
                  } : null,
                ),
                SizedBox(height: tokens.spacing.lg),
                _SectionLabel('Ringkasan mingguan'),
                SwitchListTile(
                  title: const Text('Aktifkan ringkasan mingguan'),
                  subtitle: const Text('Sabtu 10:00 default'),
                  value: _v.weeklySummaryEnabled,
                  onChanged: (v) async {
                    await _settings!.setWeeklyEnabled(v);
                    setState(() {});
                  },
                ),
                SizedBox(height: tokens.spacing.lg),
                _SectionLabel('Quiet hours + frequency cap'),
                _RangeTile(
                  label: 'Mulai quiet',
                  value: _v.quietStartHour,
                  onChange: (h) async {
                    await _settings!.setQuietStart(h);
                    setState(() {});
                  },
                ),
                _RangeTile(
                  label: 'Akhir quiet',
                  value: _v.quietEndHour,
                  onChange: (h) async {
                    await _settings!.setQuietEnd(h);
                    setState(() {});
                  },
                ),
                ListTile(
                  title: const Text('Max notifikasi per hari'),
                  trailing: DropdownButton<int>(
                    value: _v.dailyFrequencyCap,
                    items: const [1, 2, 3, 5]
                        .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                        .toList(),
                    onChanged: (n) async {
                      if (n == null) return;
                      await _settings!.setDailyCap(n);
                      setState(() {});
                    },
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  // ignore: unused_element_parameter
  const _SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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

class _RangeTile extends StatelessWidget {
  const _RangeTile({required this.label, required this.value, required this.onChange});
  final String label;
  final int value;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: DropdownButton<int>(
        value: value,
        items: List.generate(24, (i) => i)
            .map((h) => DropdownMenuItem(
                  value: h,
                  child: Text('${h.toString().padLeft(2, '0')}:00'),
                ))
            .toList(),
        onChanged: (h) {
          if (h != null) onChange(h);
        },
      ),
    );
  }
}
