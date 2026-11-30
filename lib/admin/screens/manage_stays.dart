import 'package:flutter/material.dart';

import '../../resources/database_helper.dart';
import '../../resources/stay.dart';
import '../../resources/stay_image.dart';
import '../widgets/admin_navbar.dart';
import 'add_stay.dart';

class ManageStays extends StatefulWidget {
  const ManageStays({super.key});

  @override
  State<ManageStays> createState() => _ManageStaysState();
}

class _ManageStaysState extends State<ManageStays> {
  List<Stay> stays = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStays();
  }

  Future<void> _loadStays() async {
    final data = await DatabaseHelper.instance.getAllStays();
    if (!mounted) return;
    setState(() {
      stays = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteStay(Stay stay) async {
    if (stay.id == null) return;
    await DatabaseHelper.instance.deleteStay(stay.id!);
    if (!mounted) return;
    await _loadStays();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Stay deleted successfully')),
    );
  }

  Future<void> _openAddOrEditStay({Stay? stay}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => AddStay(stay: stay)),
    );
    if (result == true) {
      _loadStays();
    }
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
                  'Stays Lists',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 24,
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
            : stays.isEmpty
                ? const Center(
                    child: Text(
                      'No stays found. Tap + to add a stay.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 5, bottom: 100),
                    itemCount: stays.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: buildStayCard(stays[index]),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddOrEditStay(),
        backgroundColor: const Color(0xFFF58761),
        child: const Icon(Icons.add, color: Colors.white, size: 35),
      ),
      bottomNavigationBar: const AdminNavBar(selectedIndex: 1),
    );
  }

  Widget buildStayCard(Stay stay) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==================================
            // IMAGE + NAME
            // ==================================
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildStayImage(
                  stay.image,
                  width: 95,
                  height: 95,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 95,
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

            const SizedBox(width: 10),

            // ==================================
            // DETAILS
            // ==================================
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stay.address, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  if (stay.contact.isNotEmpty)
                    Text(
                      'Contact Number: ${stay.contact}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    'Type of Room: ${stay.rooms}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Occupancy: ${stay.occupancy}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (stay.meals.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Meals: ${stay.meals}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                  if (stay.gender.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Gender: ${stay.gender}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                  if (stay.price > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Price: ₹${stay.price} per month',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),

            // ==================================
            // EDIT + DELETE
            // ==================================
            Column(
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _openAddOrEditStay(stay: stay),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _deleteStay(stay),
                    icon: const Icon(Icons.delete, color: Colors.red, size: 23),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
