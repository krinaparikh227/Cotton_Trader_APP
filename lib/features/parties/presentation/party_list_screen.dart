/// Party list screen — shows all parties with search & filter.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/theme/color_scheme.dart';
import '../data/party_repository.dart';
import 'widgets/party_card.dart';
import 'widgets/party_search_bar.dart';

/// Active search query for the parties screen.
final _searchQueryProvider = StateProvider<String>((ref) => '');

/// Displays the list of all parties with search and filter.
class PartyListScreen extends ConsumerWidget {
  const PartyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(_searchQueryProvider);
    final partiesAsync = ref.watch(
      searchQuery.isEmpty ? partiesProvider : partySearchProvider(searchQuery),
    );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parties'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => context.push('/parties/new').then((_) {
              ref.invalidate(partiesProvider);
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Search Bar ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: PartySearchBar(
              onChanged: (query) {
                ref.read(_searchQueryProvider.notifier).state = query;
              },
            ),
          ),

          // ─── Party List ───────────────────────────────────────
          Expanded(
            child: partiesAsync.when(
              data: (parties) {
                if (parties.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          searchQuery.isEmpty
                              ? 'No parties added yet'
                              : 'No results for "$searchQuery"',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        if (searchQuery.isEmpty) ...[
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: () => context.push('/parties/new'),
                            icon: const Icon(Icons.add),
                            label: const Text('Add First Party'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(partiesProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: parties.length,
                    itemBuilder: (context, index) {
                      final party = parties[index];
                      return PartyCard(
                        party: party,
                        onTap: () => context.push('/parties/${party.id}').then((_) {
                          ref.invalidate(partiesProvider);
                        }),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
