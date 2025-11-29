import 'package:flutter/material.dart';
import 'package:myapp/features/stok_vitamin/controllers/stok_controller.dart';
import 'package:myapp/features/stok_vitamin/models/stok_model.dart';

class StokVitaminPage extends StatefulWidget {
  const StokVitaminPage({super.key});

  @override
  State<StokVitaminPage> createState() => _StokVitaminPageState();
}

class _StokVitaminPageState extends State<StokVitaminPage> {
  final StokController _controller = StokController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Semua';
  String _searchTerm = '';

  static const Color _primaryColor = Color(0xFF027AB4);
  static const Color _backgroundColor = Color(0xFFC7E6FF);

  final List<String> _filters = ['Semua', 'Obat', 'Vitamin', 'Stok Rendah'];

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      _searchTerm = _searchController.text;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Stok Obat dan Vitamin',
            style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: _backgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBarAndFilters(),
          Expanded(
            child: FutureBuilder<List<StokModel>>(
              future: _controller.getAllStock(
                categoryFilter:
                    _selectedFilter != 'Stok Rendah' ? _selectedFilter : null,
                searchTerm: _searchTerm,
                lowStockOnly: _selectedFilter == 'Stok Rendah',
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Gagal memuat data: ${snapshot.error}'));
                }

                final stockList = snapshot.data ?? [];

                if (stockList.isEmpty) {
                  return const Center(
                      child: Text(
                          'Tidak ada stok yang tersedia atau sesuai filter.'));
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daftar Stok & Ketersediaan',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      ...stockList.map(_buildStokCard),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget Components ---

  Widget _buildSearchBarAndFilters() {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 15),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            onSubmitted: (value) => _applyFilter(_selectedFilter),
            decoration: InputDecoration(
              hintText: 'Cari stok obat atau vitamin',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25.0),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
            ),
          ),
          const SizedBox(height: 15),

          // Filter Buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((filter) {
                final isSelected = filter == _selectedFilter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: _primaryColor,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        _applyFilter(filter);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStokCard(StokModel item) {
    IconData icon;
    Color iconColor;

    if (item.category == 'Obat') {
      icon = Icons.medical_services;
      iconColor = _primaryColor;
    } else {
      // Vitamin
      icon = Icons.local_hospital_outlined;
      iconColor = _primaryColor;
    }

    String statusText = item.status;
    Color statusColor;
    Widget statusChip;

    switch (statusText) {
      case 'Tersedia':
        statusColor = Colors.green;
        statusChip = Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 18),
            const SizedBox(width: 4),
            Text('Tersedia',
                style:
                    TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
          ],
        );
        break;
      case 'Stok Rendah':
        statusColor = Colors.orange;
        statusChip = Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange, size: 18),
            const SizedBox(width: 4),
            Text('Stok Rendah',
                style:
                    TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
          ],
        );
        break;
      case 'Habis':
      default:
        statusColor = Colors.red;
        statusChip = Row(
          children: [
            const Icon(Icons.cancel, color: Colors.red, size: 18),
            const SizedBox(width: 4),
            Text('Habis',
                style:
                    TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
          ],
        );
        break;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, size: 30, color: iconColor),
        title: Text(item.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: statusChip,
        onTap: () {
         
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${item.name} - Status: ${item.status}')),
          );
        },
      ),
    );
  }
}
