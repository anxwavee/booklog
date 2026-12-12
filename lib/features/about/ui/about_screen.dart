import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  String get _mode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '...'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              _row('Version', version),
              _row('Build mode', _mode),
              _row('Environment', Env.name),
              _row('Catalogue host', Env.catalogueHost),
              _row(
                'Collection host',
                Env.useFakes ? 'fakes (no network)' : Env.collectionHost,
              ),
              ListTile(
                title: const Text('Licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'BookLog',
                  applicationVersion: info?.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String title, String value) {
    return ListTile(title: Text(title), subtitle: Text(value));
  }
}
