import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'booking_screen.dart';

class TokoScreen extends StatefulWidget {
  final bool showBackButton;

  const TokoScreen({super.key, this.showBackButton = true});

  @override
  State<TokoScreen> createState() => _TokoScreenState();
}

class _TokoScreenState extends State<TokoScreen> {
  static const Color teal = RwsTheme.teal;
  static const Color navy = RwsTheme.navy;

  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoriteProducts = {};

  String selectedCategory = 'Semua';
  String searchQuery = '';

  final List<String> categories = [
    'Semua',
    'Favorit',
    'Oli',
    'Mesin',
    'CVT',
    'Rem',
    'Ban',
    'Kelistrikan',
  ];

  final List<Map<String, dynamic>> products = [
    {
      'name': 'Oli Mesin',
      'category': 'Oli',
      'price': 65000,
      'stock': 12,
      'icon': Icons.oil_barrel_rounded,
      'description': 'Oli mesin untuk membantu menjaga performa dan perlindungan mesin motor.',
    },
    {
      'name': 'Oli Gardan',
      'category': 'Oli',
      'price': 35000,
      'stock': 10,
      'icon': Icons.water_drop_rounded,
      'description': 'Oli gardan untuk perawatan sistem transmisi motor matic.',
    },
    {
      'name': 'Busi Motor',
      'category': 'Mesin',
      'price': 25000,
      'stock': 15,
      'icon': Icons.electrical_services_rounded,
      'description': 'Busi motor untuk mendukung proses pembakaran mesin.',
    },
    {
      'name': 'Kampas Rem',
      'category': 'Rem',
      'price': 45000,
      'stock': 8,
      'icon': Icons.disc_full_rounded,
      'description': 'Kampas rem untuk membantu menjaga kinerja pengereman.',
    },
    {
      'name': 'V-Belt',
      'category': 'CVT',
      'price': 95000,
      'stock': 6,
      'icon': Icons.settings_rounded,
      'description':
          'Komponen CVT untuk meneruskan tenaga pada sistem transmisi motor.',
    },
    {
      'name': 'Roller CVT',
      'category': 'CVT',
      'price': 55000,
      'stock': 10,
      'icon': Icons.circle_outlined,
      'description':
          'Roller CVT untuk mendukung kinerja sistem transmisi otomatis.',
    },
    {
      'name': 'Ban Motor',
      'category': 'Ban',
      'price': 180000,
      'stock': 4,
      'icon': Icons.tire_repair_rounded,
      'description': 'Ban motor untuk kebutuhan penggantian ban kendaraan.',
    },
    {
      'name': 'Aki Motor',
      'category': 'Kelistrikan',
      'price': 220000,
      'stock': 5,
      'icon': Icons.battery_charging_full_rounded,
      'description':
          'Aki motor untuk menyuplai kebutuhan kelistrikan kendaraan.',
    },
    {
      'name': 'Filter Udara',
      'category': 'Mesin',
      'price': 40000,
      'stock': 9,
      'icon': Icons.air_rounded,
      'description':
          'Filter udara untuk membantu menyaring udara yang masuk ke mesin.',
    },
  ];

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get mutedColor =>
      isDarkMode ? const Color(0xFFB8C4CC) : const Color(0xFF718096);

  List<Map<String, dynamic>> get filteredProducts {
    return products.where((product) {
      final productName = product['name'].toString();
      final matchesCategory =
          selectedCategory == 'Semua' ||
          (selectedCategory == 'Favorit'
              ? _favoriteProducts.contains(productName)
              : product['category'] == selectedCategory);

      final name = productName.toLowerCase();
      final matchesSearch = name.contains(searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  String formatRupiah(int price) {
    final value = price.toString();
    final result = value.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp$result';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedProducts = filteredProducts;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildSearch()),
            SliverToBoxAdapter(child: _buildBanner()),
            SliverToBoxAdapter(child: _buildCategories()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedCategory == 'Semua'
                            ? 'Semua Produk'
                            : 'Kategori $selectedCategory',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      '${displayedProducts.length} produk',
                      style: TextStyle(color: mutedColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            if (displayedProducts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 25),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildProductCard(displayedProducts[index]);
                  }, childCount: displayedProducts.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    final canPop = widget.showBackButton && Navigator.canPop(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
      child: Row(
        children: [
          if (canPop) ...[
            Material(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () => Navigator.pop(context),
                child: const SizedBox(
                  width: 43,
                  height: 43,
                  child: Icon(Icons.arrow_back_rounded),
                ),
              ),
            ),
            const SizedBox(width: 13),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: RwsTheme.brandGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'RWS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RWS SHOP',
                  style: TextStyle(
                    color: teal,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  'Sparepart dan kebutuhan motor',
                  style: TextStyle(color: mutedColor, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.storefront_rounded, color: teal),
          ),
        ],
      ),
    );
  }

  // SEARCH

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
          ),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Cari oli, ban, busi, sparepart...',
            hintStyle: TextStyle(color: mutedColor, fontSize: 12),
            prefixIcon: const Icon(Icons.search_rounded, color: teal),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        searchQuery = '';
                      });
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // BANNER

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 5),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [teal, navy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: Icon(
              Icons.shopping_bag_rounded,
              size: 85,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RWS SPAREPART',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Lengkapi kebutuhan\nmotor kesayanganmu!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Temukan berbagai sparepart pilihan di RWS Racing.',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KATEGORI

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: Text(
            'Kategori Produk',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final selected = selectedCategory == category;

              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    selectedCategory = category;
                  });
                },
                selectedColor: teal,
                backgroundColor: Theme.of(context).cardColor,
                labelStyle: TextStyle(
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
                side: BorderSide(
                  color: selected
                      ? teal
                      : Theme.of(context).dividerColor.withValues(alpha: 0.3),
                ),
                showCheckmark: false,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // PRODUCT CARD

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => _showProductDetail(product),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          product['icon'] as IconData,
                          size: 56,
                          color: teal,
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () {
                            final pName = product['name'].toString();
                            setState(() {
                              if (_favoriteProducts.contains(pName)) {
                                _favoriteProducts.remove(pName);
                              } else {
                                _favoriteProducts.add(pName);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _favoriteProducts.contains(
                                    product['name'].toString(),
                                  )
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 16,
                              color:
                                  _favoriteProducts.contains(
                                    product['name'].toString(),
                                  )
                                  ? Colors.redAccent
                                  : mutedColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product['name'].toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                formatRupiah(product['price'] as int),
                style: const TextStyle(
                  color: teal,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 12, color: mutedColor),
                  const SizedBox(width: 4),
                  Text(
                    'Stok ${product['stock']}',
                    style: TextStyle(color: mutedColor, fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showProductDetail(product),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Lihat Detail',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DETAIL PRODUK

  void _showProductDetail(Map<String, dynamic> product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: mutedColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  height: 160,
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    product['icon'] as IconData,
                    color: teal,
                    size: 75,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  product['name'].toString(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  formatRupiah(product['price'] as int),
                  style: const TextStyle(
                    color: teal,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _detailBadge(
                      Icons.category_outlined,
                      product['category'].toString(),
                    ),
                    const SizedBox(width: 8),
                    _detailBadge(
                      Icons.inventory_2_outlined,
                      'Stok ${product['stock']}',
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  product['description'].toString(),
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final productName = product['name'].toString();
                      final priceInt = product['price'] as int;
                      final category = product['category'].toString();
                      final desc = product['description'].toString();
                      Navigator.pop(context);
                      Navigator.push(
                        this.context,
                        rwsPageRoute(
                          BookingScreen(
                            namaLayanan: 'Pemasangan $productName',
                            hargaLayanan: formatRupiah(priceInt),
                            hargaEstimasi: priceInt,
                            detailLayanan: 'Sparepart ($category): $desc',
                            catatanTambahan:
                                'Pemesanan & pemasangan $productName di bengkel.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: const Text('Pesan & Pasang di Bengkel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: teal, size: 14),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: teal,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 55, color: mutedColor),
            const SizedBox(height: 12),
            Text(
              'Produk tidak ditemukan',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Coba gunakan kata kunci atau kategori lain.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
