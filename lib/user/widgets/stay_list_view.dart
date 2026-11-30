import 'package:flutter/material.dart';

import '../../resources/database_helper.dart';
import '../../resources/stay.dart';
import '../../resources/stay_image.dart';

class StayListView extends StatefulWidget {
  final String title;
  final String? categoryFilter;

  const StayListView({
    super.key,
    required this.title,
    this.categoryFilter,
  });

  @override
  State<StayListView> createState() => _StayListViewState();
}

class _StayListViewState extends State<StayListView> {
  List<Stay> _stays = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStays();
  }

  @override
  void didUpdateWidget(covariant StayListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryFilter != widget.categoryFilter) {
      _loadStays();
    }
  }

  Future<void> _loadStays() async {
    setState(() => _isLoading = true);
    final db = DatabaseHelper.instance;
    final data = widget.categoryFilter == null
        ? await db.getAllStays()
        : await db.getStaysByCategory(widget.categoryFilter!);
    if (!mounted) return;
    setState(() {
      _stays = data;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite(Stay stay) async {
    if (stay.id == null) return;
    final newState = !stay.isFavorite;
    await DatabaseHelper.instance.toggleFavorite(stay.id!, newState);
    if (!mounted) return;
    setState(() {
      final idx = _stays.indexWhere((s) => s.id == stay.id);
      if (idx != -1) {
        _stays[idx] = _stays[idx].copyWith(isFavorite: newState);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(
          newState ? 'Added to saved stays' : 'Removed from saved stays',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            widget.title,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _stays.isEmpty
                  ? const Center(
                      child: Text(
                        'No stays available.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadStays,
                      child: ListView.builder(
                        itemCount: _stays.length,
                        itemBuilder: (context, index) {
                          return _buildStayCard(_stays[index]);
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildStayCard(Stay stay) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildStayImage(
                  stay.image,
                  width: 100,
                  height: 100,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 100,
                  child: Text(
                    stay.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stay.address),
                  const SizedBox(height: 4),
                  Text('Contact Number: ${stay.contact}'),
                  Text('Type of Room: ${stay.rooms}'),
                  Text('Occupancy: ${stay.occupancy}'),
                  Text('Meals: ${stay.meals}'),
                  Text('Gender: ${stay.gender}'),
                  if (stay.price > 0) Text('Price: ₹${stay.price} per month'),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _toggleFavorite(stay),
              icon: Icon(
                stay.isFavorite ? Icons.favorite : Icons.favorite_border,
                size: 32,
                color: stay.isFavorite ? Colors.red : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
