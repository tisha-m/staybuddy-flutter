import 'package:flutter/material.dart';

import '../../resources/database_helper.dart';
import '../../resources/stay.dart';
import '../../resources/stay_image.dart';
import '../widgets/user_navbar.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Stay> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final data = await DatabaseHelper.instance.getFavoriteStays();
    if (!mounted) return;
    setState(() {
      _favorites = data;
      _isLoading = false;
    });
  }

  Future<void> _removeFavorite(Stay stay) async {
    if (stay.id == null) return;
    await DatabaseHelper.instance.toggleFavorite(stay.id!, false);
    if (!mounted) return;
    await _loadFavorites();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 1),
        content: Text('Removed from saved stays'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Saved Stays',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _favorites.isEmpty
                ? const Center(
                    child: Text(
                      'No saved stays yet.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadFavorites,
                    child: ListView.builder(
                      itemCount: _favorites.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: buildFavoriteCard(_favorites[index]),
                        );
                      },
                    ),
                  ),
      ),
      bottomNavigationBar: const UserNavBar(selectedIndex: 2),
    );
  }

  Widget buildFavoriteCard(Stay stay) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildStayImage(
                  stay.image,
                  width: 90,
                  height: 90,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 90,
                  child: Text(
                    stay.name,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stay.address, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 7),
                  Text(
                    'Contact Number: ${stay.contact}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Type of Room: ${stay.rooms}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Occupancy: ${stay.occupancy}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Meals: ${stay.meals}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _removeFavorite(stay),
              child: const Icon(
                Icons.favorite,
                color: Colors.red,
                size: 25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
