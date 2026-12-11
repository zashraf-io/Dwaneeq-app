import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/update.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';

void _openReleases() =>
    launchUrl(Uri.parse(releasesPage), mode: LaunchMode.externalApplication);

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
          FilledButton(
            onPressed: _openReleases,
            child: Text(texts.updateGet(newer)),
          )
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
    return Panel(
      children: [
        TextButton.icon(
          icon: const Icon(Icons.system_update_alt, size: 18),
          label: Text(context.texts.updateGet(newer)),
          onPressed: _openReleases,
        ),
      ],
    );
  }
}
