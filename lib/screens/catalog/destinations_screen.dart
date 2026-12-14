import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/api_config.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/travel_cards.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _runSearch() {
    context.read<CatalogProvider>().fetchDestinations(query: _searchCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          if (catalog.destinationQuery.isNotEmpty ||
              catalog.selectedInterests.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                _searchCtrl.clear();
                catalog.clearFilters();
                catalog.fetchDestinations(query: '');
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Lihat semua'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => catalog.fetchDestinations(query: _searchCtrl.text),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EyebrowLabel('JELAJAHI PANDEGLANG'),
                    const SizedBox(height: 4),
                    const Text(
                      'Temukan tempat favorit Anda',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Cari destinasi atau pilih minat untuk mendapatkan rekomendasi yang lebih relevan.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _searchCtrl,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _runSearch(),
                              decoration: const InputDecoration(
                                hintText: 'Cari nama, lokasi, aktivitas, atau suasana…',
                                prefixIcon: Icon(Icons.search),
                              ),
                            ),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              onPressed: _runSearch,
                              icon: const Icon(Icons.search, size: 18),
                              label: const Text('Cari & rekomendasikan'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1),
                            ),
                            const Text(
                              'Minat perjalanan (pilih satu atau lebih)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: ApiConfig.cbfInterests.map((interest) {
                                final selected =
                                    catalog.selectedInterests.contains(interest);
                                return FilterChip(
                                  label: Text(interest),
                                  selected: selected,
                                  onSelected: (_) {
                                    catalog.toggleInterest(interest);
                                    catalog.fetchDestinations(
                                      query: _searchCtrl.text,
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Rekomendasi Content-Based Filtering',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  catalog.hasPreferences
                                      ? 'Kata kunci diproses dengan stemming, lalu diurutkan memakai TF-IDF & Cosine Similarity.'
                                      : 'Masukkan kata kunci atau pilih minat untuk memeringkat kecocokan destinasi.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${catalog.destinations.length} pilihan untuk perjalanan Anda${catalog.hasPreferences ? ' · diurutkan berdasarkan kecocokan' : ''}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (catalog.loadingDestinations)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (catalog.error != null)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.muted),
                        const SizedBox(height: 12),
                        Text(catalog.error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _runSearch,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (catalog.destinations.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search, size: 40, color: AppColors.accent),
                            const SizedBox(height: 10),
                            const Text(
                              'Belum ada perjalanan yang cocok',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Coba kata kunci atau minat lain, atau lihat semua pilihan.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.secondaryText),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                catalog.clearFilters();
                                catalog.fetchDestinations(query: '');
                              },
                              child: const Text('Lihat semua'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                sliver: SliverList.separated(
                  itemCount: catalog.destinations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) =>
                      TravelDestinationCard(item: catalog.destinations[idx]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
