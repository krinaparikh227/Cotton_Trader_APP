/// Party detail screen — view party info, stats, and actions.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/constants/gst_constants.dart';
import '../../../core/theme/color_scheme.dart';
import '../../../core/database/app_database.dart';
import '../../../main.dart';
import '../data/party_repository.dart';

/// Displays full party profile with stats and action buttons.
class PartyDetailScreen extends ConsumerWidget {
  final String partyId;

  const PartyDetailScreen({super.key, required this.partyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partyAsync = ref.watch(partyByIdProvider(partyId));
    final theme = Theme.of(context);

    return partyAsync.when(
      data: (party) {
        if (party == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Party')),
            body: const Center(child: Text('Party not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(party.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/parties/${party.id}/edit').then((_) {
                  ref.invalidate(partyByIdProvider(partyId));
                }),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'delete') {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Party?'),
                        content: Text('Are you sure you want to delete "${party.name}"?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref.read(partyRepositoryProvider).deleteParty(party.id);
                      ref.invalidate(partiesProvider);
                      if (context.mounted) context.pop();
                    }
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'delete', child: Text('Delete Party')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ─── Party Info Card ──────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          party.name.substring(0, 1).toUpperCase(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(party.name, style: theme.textTheme.titleLarge),
                      if (party.gstin != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'GSTIN: ${party.gstin}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                      if (party.stateCode != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          stateNameFromCode(party.stateCode) ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Contact buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (party.phone != null && party.phone!.isNotEmpty) ...[
                            _ContactButton(
                              icon: Icons.call,
                              label: 'Call',
                              onTap: () => launchUrl(Uri.parse('tel:${party.phone}')),
                            ),
                            const SizedBox(width: 16),
                            _ContactButton(
                              icon: Icons.message,
                              label: 'WhatsApp',
                              color: const Color(0xFF25D366),
                              onTap: () => launchUrl(
                                Uri.parse('https://wa.me/91${party.phone}'),
                              ),
                            ),
                            const SizedBox(width: 16),
                          ],
                          if (party.email != null && party.email!.isNotEmpty)
                            _ContactButton(
                              icon: Icons.email,
                              label: 'Email',
                              onTap: () => launchUrl(Uri.parse('mailto:${party.email}')),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ─── Quick Actions ────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/parties/${party.id}/ledger'),
                      icon: const Icon(Icons.menu_book),
                      label: const Text('Ledger'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/bills/new/sale?partyId=${party.id}'),
                      icon: const Icon(Icons.receipt),
                      label: const Text('New Bill'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/payments/new?partyId=${party.id}'),
                      icon: const Icon(Icons.payments),
                      label: const Text('Payment'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── Details ──────────────────────────────────────
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Details', style: theme.textTheme.titleMedium),
                      const Divider(),
                      _DetailRow(label: 'Party Type', value: party.partyType.toUpperCase()),
                      if (party.address != null)
                        _DetailRow(label: 'Address', value: party.address!),
                      if (party.city != null)
                        _DetailRow(label: 'City', value: party.city!),
                      _DetailRow(
                        label: 'Opening Balance',
                        value: formatCurrency(party.openingBalance),
                        valueColor: party.openingBalance >= 0 ? AppColors.profit : AppColors.loss,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Party')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Party')),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ContactButton({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: c, size: 22),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: valueColor,
                    fontWeight: valueColor != null ? FontWeight.w600 : null,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
