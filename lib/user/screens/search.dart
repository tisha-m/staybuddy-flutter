import 'package:flutter/material.dart';

import '../../resources/database_helper.dart';
import '../../resources/stay.dart';
import '../../resources/stay_image.dart';
import '../widgets/user_navbar.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();

  String searchText = '';
  String selectedGender = '';
  String selectedRoom = '';
  String selectedOccupancy = '';

  List<Stay> _allStays = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStays();
  }

  Future<void> _loadStays() async {
    final stays = await DatabaseHelper.instance.getAllStays();
    if (!mounted) return;
    setState(() {
      _allStays = stays;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void searchStay(String value) {
    setState(() {
      searchText = value.trim();
    });
  }

  bool _matchesRoom(String rooms, String filter) {
    final lower = rooms.toLowerCase();
    if (filter == 'Non-AC') {
      return lower.contains('non-ac');
    }
    if (filter == 'AC') {
      return lower.contains('both ac') ||
          lower == 'ac' ||
          (lower.contains('ac') &&
              !lower.contains('only non-ac') &&
              !lower.startsWith('non-ac'));
    }
    return true;
  }

  bool _matchesOccupancy(String occupancy, String filter) {
    final lower = occupancy.toLowerCase();
    final f = filter.toLowerCase();
    if (f == 'double' && lower.contains('twin')) return true;
    return lower.contains(f);
  }

  List<Stay> get filteredStays {
    return _allStays.where((stay) {
      if (searchText.isNotEmpty) {
        final query = searchText.toLowerCase();
        final matchesName = stay.name.toLowerCase().contains(query);
        final matchesAddress = stay.address.toLowerCase().contains(query);
        final matchesCategory = stay.category.toLowerCase().contains(query);
        if (!matchesName && !matchesAddress && !matchesCategory) return false;
      }

      if (selectedGender.isNotEmpty &&
          stay.gender.toLowerCase() != selectedGender.toLowerCase()) {
        return false;
      }

      if (selectedRoom.isNotEmpty && !_matchesRoom(stay.rooms, selectedRoom)) {
        return false;
      }

      if (selectedOccupancy.isNotEmpty &&
          !_matchesOccupancy(stay.occupancy, selectedOccupancy)) {
        return false;
      }

      return true;
    }).toList();
  }

  bool get showResult {
    return searchText.isNotEmpty ||
        selectedGender.isNotEmpty ||
        selectedRoom.isNotEmpty ||
        selectedOccupancy.isNotEmpty;
  }

  void clearFilters() {
    setState(() {
      searchController.clear();
      searchText = '';
      selectedGender = '';
      selectedRoom = '';
      selectedOccupancy = '';
    });
  }

  Future<void> _toggleFavorite(Stay stay) async {
    if (stay.id == null) return;
    final newState = !stay.isFavorite;
    await DatabaseHelper.instance.toggleFavorite(stay.id!, newState);
    if (!mounted) return;
    setState(() {
      final idx = _allStays.indexWhere((s) => s.id == stay.id);
      if (idx != -1) {
        _allStays[idx] = _allStays[idx].copyWith(isFavorite: newState);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredStays;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Search',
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
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: searchStay,
              decoration: InputDecoration(
                hintText: 'Search by city, area or locality...',
                prefixIcon: const Icon(Icons.search, size: 28),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE0E0E0),
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF428D52),
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 45,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    filterChip('Male', selectedGender, () {
                      setState(() {
                        selectedGender = selectedGender == 'Male' ? '' : 'Male';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Female', selectedGender, () {
                      setState(() {
                        selectedGender =
                            selectedGender == 'Female' ? '' : 'Female';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Co-Living', selectedGender, () {
                      setState(() {
                        selectedGender =
                            selectedGender == 'Co-Living' ? '' : 'Co-Living';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('AC', selectedRoom, () {
                      setState(() {
                        selectedRoom = selectedRoom == 'AC' ? '' : 'AC';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Non-AC', selectedRoom, () {
                      setState(() {
                        selectedRoom = selectedRoom == 'Non-AC' ? '' : 'Non-AC';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Single', selectedOccupancy, () {
                      setState(() {
                        selectedOccupancy =
                            selectedOccupancy == 'Single' ? '' : 'Single';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Double', selectedOccupancy, () {
                      setState(() {
                        selectedOccupancy =
                            selectedOccupancy == 'Double' ? '' : 'Double';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Triple', selectedOccupancy, () {
                      setState(() {
                        selectedOccupancy =
                            selectedOccupancy == 'Triple' ? '' : 'Triple';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Four', selectedOccupancy, () {
                      setState(() {
                        selectedOccupancy =
                            selectedOccupancy == 'Four' ? '' : 'Four';
                      });
                    }),
                    const SizedBox(width: 8),
                    filterChip('Five', selectedOccupancy, () {
                      setState(() {
                        selectedOccupancy =
                            selectedOccupancy == 'Five' ? '' : 'Five';
                      });
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            if (showResult)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: clearFilters,
                  child: const Text(
                    'Clear Filters',
                    style: TextStyle(
                      color: Color(0xFF356B48),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : showResult
                      ? (results.isEmpty
                          ? Center(
                              child: Text(
                                'No matching stays found.',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.only(top: 5, bottom: 20),
                              itemCount: results.length + 1,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Text(
                                      '${results.length.toString().padLeft(2, '0')} stays found',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                  );
                                }
                                final item = results[index - 1];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: buildResultCard(item),
                                );
                              },
                            ))
                      : buildEmptySearch(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const UserNavBar(selectedIndex: 1),
    );
  }

  Widget filterChip(String text, String selectedValue, VoidCallback onTap) {
    final bool isSelected = selectedValue == text;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF356B48) : const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF356B48),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget buildEmptySearch() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 130, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text(
            'Search your perfect stay!',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget buildResultCard(Stay item) {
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
                  item.image,
                  width: 90,
                  height: 90,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 90,
                  child: Text(
                    item.name,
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
                  Text(item.address, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 7),
                  Text(
                    'Contact Number: ${item.contact}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Type of Room: ${item.rooms}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Occupancy: ${item.occupancy}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Meals: ${item.meals}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _toggleFavorite(item),
              child: Icon(
                item.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: item.isFavorite ? Colors.red : Colors.black,
                size: 25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
