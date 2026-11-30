import 'package:flutter/material.dart';

import '../widgets/stay_list_view.dart';

class HostelHome extends StatelessWidget {
  const HostelHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const StayListView(
      title: 'Recommended Hostels',
      categoryFilter: 'Hostel',
    );
  }
}
