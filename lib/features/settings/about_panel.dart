import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/update.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';

void _openReleases() =>
    launchUrl(Uri.parse(releasesPage), mode: LaunchMode.externalApplication);

/// Downloads and installs [release] where the app can, otherwise opens the
/// download page. On Windows it asks first, because the app closes.
class UpdateButton extends ConsumerWidget {
  const UpdateButton(this.release, {super.key, this.filled = false});

  final Release release;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final installer = ref.watch(updateInstallerProvider);
    if (installer == null || !release.canInstall) {
      return _button(
        icon: Icons.open_in_new,
        label: texts.updateGet(release.version),
        onPressed: _openReleases,
      );
    }
    final run = ref.watch(updateRunProvider);
    Future<void> start() async {
      if (installer.asksFirst &&
          !await askToConfirm(
            context,
            title: texts.updateAskTitle(release.version),
            text: texts.updateAskText,
            confirm: texts.updateNow,
          )) {
        return;
      }
      await ref.read(updateRunProvider.notifier).run(release);
    }

    final note = switch (run) {
      UpdateFailedRun() => texts.updateFailed,
      UpdateNeedsPermission() => texts.updateAllow,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (run case UpdateDownloading(:final done)) ...[
          Text(
            texts.updateDownloading('\u2066${(done * 100).floor()}\u2069'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: done),
        ] else
          _button(
            icon: Icons.system_update_alt,
            label: texts.updateInstall(release.version),
            onPressed: start,
          ),
        if (note != null) ...[
          const SizedBox(height: 8),
          Text(
            note,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.look.muted),
          ),
          if (run is UpdateFailedRun)
            TextButton(
              onPressed: _openReleases,
              child: Text(texts.updateFromSite),
            ),
        ],
      ],
    );
  }

  Widget _button({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => filled
      ? FilledButton(onPressed: onPressed, child: Text(label))
      : TextButton.icon(
          icon: Icon(icon, size: 18),
          label: Text(label),
          onPressed: onPressed,
        );
}

/// The version, and whether there is a newer one.
class AboutPanel extends ConsumerWidget {
  const AboutPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final update = ref.watch(updateProvider);
    final newer = update.value;
    return Panel(
      title: texts.about,
      children: [
        Text(
          texts.version('\u2066$appVersion\u2069'),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.look.muted),
        ),
        const SizedBox(height: 10),
        if (newer != null)
          UpdateButton(newer, filled: true)
        else
          TextButton(
            onPressed: update.isLoading
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    ref.invalidate(updateProvider);
                    if (await ref.read(updateProvider.future) == null) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(texts.updateNone)),
                      );
                    }
                  },
            child: Text(texts.updateCheck),
          ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: texts.appName,
            applicationVersion: appVersion,
            applicationLegalese:
                'Copyright (C) 2026 Ziad Ashraf Mostafa\nGPL-3.0',
          ),
          child: Text(texts.licences),
        ),
      ],
    );
  }
}

/// Shown on Home only when there is a newer version.
class UpdateNotice extends ConsumerWidget {
  const UpdateNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newer = ref.watch(updateProvider).value;
    if (newer == null) return const SizedBox.shrink();
    return Panel(children: [UpdateButton(newer)]);
  }
}
