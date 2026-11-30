import 'package:flutter/material.dart';

import '../../resources/database_helper.dart';
import '../../resources/imagestring.dart';
import '../../resources/stay.dart';
import '../widgets/admin_navbar.dart';

class AddStay extends StatefulWidget {
  final Stay? stay;

  const AddStay({super.key, this.stay});

  @override
  State<AddStay> createState() => _AddStayState();
}

class _AddStayState extends State<AddStay> {
  // Category dropdown
  String selectedCategory = 'Category of stay';

  // Accommodation type
  String accommodationType = 'Male';

  // Text controllers
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final contactController = TextEditingController();
  final occupancyController = TextEditingController();
  final roomTypeController = TextEditingController();
  final mealsController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();

  bool _isSaving = false;

  bool get _isEditing => widget.stay != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.stay;
    if (existing != null) {
      if (existing.category == 'PG' ||
          existing.category == 'Hostel' ||
          existing.category == 'Room') {
        selectedCategory = existing.category;
      }
      if (existing.gender == 'Male' ||
          existing.gender == 'Female' ||
          existing.gender == 'Co-Living') {
        accommodationType = existing.gender;
      }
      nameController.text = existing.name;
      addressController.text = existing.address;
      contactController.text = existing.contact;
      occupancyController.text = existing.occupancy;
      roomTypeController.text = existing.rooms;
      mealsController.text = existing.meals;
      priceController.text = existing.price > 0 ? existing.price.toString() : '';
      imageController.text = existing.image;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    contactController.dispose();
    occupancyController.dispose();
    roomTypeController.dispose();
    mealsController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  String _defaultImageFor(String category, String gender) {
    if (category == 'PG') {
      return gender == 'Female' ? girls_pg[0] : boys_pg[0];
    }
    if (category == 'Room') {
      return rooms[0];
    }
    return gender == 'Female' ? girls_hostel[0] : boys_hostel[0];
  }

  // ==========================================
  // CONFIRM (CREATE / UPDATE IN DB)
  // ==========================================

  Future<void> confirmStay() async {
    if (_isSaving) return;

    if (selectedCategory == 'Category of stay' ||
        nameController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        contactController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category and fill the required fields.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final imagePath = imageController.text.trim().isNotEmpty
        ? imageController.text.trim()
        : _defaultImageFor(selectedCategory, accommodationType);

    final parsedPrice = int.tryParse(priceController.text.trim()) ?? 0;

    final stayData = Stay(
      id: widget.stay?.id,
      name: nameController.text.trim(),
      address: addressController.text.trim(),
      category: selectedCategory,
      gender: accommodationType,
      occupancy: occupancyController.text.trim().isNotEmpty
          ? occupancyController.text.trim()
          : 'Double Sharing',
      rooms: roomTypeController.text.trim().isNotEmpty
          ? roomTypeController.text.trim()
          : 'Both AC and Non-AC',
      meals: mealsController.text.trim().isNotEmpty
          ? mealsController.text.trim()
          : 'Included 3 times a day.',
      facilities: widget.stay?.facilities ?? 'Wi-Fi, RO water, CCTV security',
      price: parsedPrice,
      contact: contactController.text.trim(),
      image: imagePath,
      isFavorite: widget.stay?.isFavorite ?? false,
    );

    if (_isEditing) {
      await DatabaseHelper.instance.updateStay(stayData);
    } else {
      await DatabaseHelper.instance.insertStay(stayData);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Stay updated successfully!' : 'Stay added successfully!',
        ),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ==========================================
      // APP BAR
      // ==========================================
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
                  'Stay Details',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      ),

      // ==========================================
      // BODY
      // ==========================================
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            const SizedBox(height: 30),

            // ======================================
            // FORM CONTAINER
            // ======================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      _isEditing ? 'Edit stay details' : 'Add details of new stay',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Category',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCategory,
                        isDense: true,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 18),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Category of stay',
                            child: Text('Category of stay'),
                          ),
                          DropdownMenuItem(value: 'PG', child: Text('PG')),
                          DropdownMenuItem(
                            value: 'Hostel',
                            child: Text('Hostel'),
                          ),
                          DropdownMenuItem(value: 'Room', child: Text('Room')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCategory = value!;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Name',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  smallTextField(controller: nameController),

                  const SizedBox(height: 6),

                  const Text(
                    'Address',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  smallTextField(controller: addressController),

                  const SizedBox(height: 6),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Contact',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            smallTextField(
                              controller: contactController,
                              keyboardType: TextInputType.phone,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Occupancy',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            smallTextField(controller: occupancyController),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Room Type',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            smallTextField(controller: roomTypeController),
                            const SizedBox(height: 6),
                            const Text(
                              'Price (₹/month)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            smallTextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Accommodation Type',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            RadioGroup<String>(
                              groupValue: accommodationType,
                              onChanged: (newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    accommodationType = newValue;
                                  });
                                }
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  accommodationRadio('Male'),
                                  accommodationRadio('Female'),
                                  accommodationRadio('Co-Living'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Meals',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  smallTextField(controller: mealsController),

                  const SizedBox(height: 6),

                  const Text(
                    'Image Asset Path (optional)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  smallTextField(controller: imageController),

                  const SizedBox(height: 15),

                  Center(
                    child: SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : confirmStay,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF58761),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _isEditing ? 'Update' : 'Confirm',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),

      bottomNavigationBar: const AdminNavBar(selectedIndex: 1),
    );
  }

  Widget smallTextField({
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return SizedBox(
      height: 32,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 12),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 0,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFF58761)),
          ),
        ),
      ),
    );
  }

  Widget accommodationRadio(String value) {
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Radio<String>(
              value: value,
              activeColor: const Color(0xFFF58761),
            ),
          ),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
