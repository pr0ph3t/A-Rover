import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/connection_status.dart';
import '../providers/rover_provider.dart';
import 'status_indicator.dart';

/// Top-of-screen panel for managing the rover connection.
///
/// Contains:
/// • App title + animated connection [StatusIndicator]
/// • IP address text field (disabled while connected / connecting)
/// • Context-sensitive action button (Connect → Connecting/Cancel → Disconnect)
class ConnectionPanel extends StatefulWidget {
  const ConnectionPanel({super.key});

  @override
  State<ConnectionPanel> createState() => _ConnectionPanelState();
}

class _ConnectionPanelState extends State<ConnectionPanel> {
  late final TextEditingController _ipCtrl;

  @override
  void initState() {
    super.initState();
    // Seed the text field with the provider's default IP address.
    _ipCtrl = TextEditingController(
      text: context.read<RoverProvider>().ipAddress,
    );
  }

  @override
  void dispose() {
    _ipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<RoverProvider>();
    final status = p.connectionStatus;
    final busy = status != ConnectionStatus.disconnected;

    return Card(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Title row ──────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'A Rover',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                StatusIndicator(status: status),
              ],
            ),

            const SizedBox(height: 10),

            // ── IP field + action button row ───────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ipCtrl,
                    enabled: !busy,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'ESP32 IP Address',
                      hintText: '192.168.4.1',
                      prefixIcon: const Icon(Icons.wifi, size: 18),
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      isDense: true,
                    ),
                    onChanged: p.setIpAddress,
                    // Allow tapping the keyboard "done" / "go" button to connect.
                    onSubmitted: (_) {
                      if (!busy) {
                        p.setIpAddress(_ipCtrl.text);
                        p.connect();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _ActionButton(status: status, provider: p, ipCtrl: _ipCtrl),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action button ──────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final ConnectionStatus status;
  final RoverProvider provider;
  final TextEditingController ipCtrl;

  const _ActionButton({
    required this.status,
    required this.provider,
    required this.ipCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      // ── Connecting: show spinner + cancel ──────────────────────────────
      ConnectionStatus.connecting => FilledButton.icon(
          onPressed: provider.disconnect,
          icon: const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
          label: const Text('Cancel'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.orange.shade700,
            foregroundColor: Colors.white,
          ),
        ),

      // ── Connected: show disconnect ─────────────────────────────────────
      ConnectionStatus.connected => FilledButton.icon(
          onPressed: provider.disconnect,
          icon: const Icon(Icons.link_off, size: 16),
          label: const Text('Disconnect'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
          ),
        ),

      // ── Disconnected: show connect ─────────────────────────────────────
      ConnectionStatus.disconnected => FilledButton.icon(
          onPressed: () {
            provider.setIpAddress(ipCtrl.text);
            provider.connect();
          },
          icon: const Icon(Icons.link, size: 16),
          label: const Text('Connect'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
          ),
        ),
    };
  }
}
