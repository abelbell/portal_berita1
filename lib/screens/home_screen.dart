import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/berita_provider.dart';
import '../widgets/berita_card.dart';
import '../widgets/loading_shimmer.dart';
import 'detail_berita_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'tambah_berita_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedKategori = 'Semua';
  final List<String> _kategoris = [
    'Semua',
    'teknologi',
    'olahraga',
    'politik',
    'ekonomi',
    'hiburan',
    'kesehatan'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BeritaProvider>(context, listen: false).fetchBerita();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final beritaProvider = Provider.of<BeritaProvider>(context);

    final filteredBerita = _selectedKategori == 'Semua'
        ? beritaProvider.beritaList
        : beritaProvider.beritaList
        .where((b) => b.kategori == _selectedKategori)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Portal Berita',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: CircleAvatar(
              backgroundImage: authProvider.user?.avatar != null
                  ? CachedNetworkImageProvider(authProvider.user!.avatar!)
                  : null,
              child: authProvider.user?.avatar == null
                  ? const Icon(Icons.person)
                  : null,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => beritaProvider.fetchBerita(),
        child: Column(
          children: [
            // Kategori Filter
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _kategoris.length,
                itemBuilder: (context, index) {
                  final kategori = _kategoris[index];
                  final isSelected = _selectedKategori == kategori;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        kategori.toUpperCase(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedKategori = kategori;
                        });
                      },
                      selectedColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),

            // Berita List
            Expanded(
              child: beritaProvider.isLoading
                  ? const LoadingShimmer()
                  : filteredBerita.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.newspaper_outlined,
                      size: 80,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tidak ada berita',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredBerita.length,
                itemBuilder: (context, index) {
                  final berita = filteredBerita[index];
                  return BeritaCard(
                    berita: berita,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailBeritaScreen(beritaId: berita.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TambahBeritaScreen()),
    );
  },
  child: const Icon(Icons.add),
),

    );
  }
}
