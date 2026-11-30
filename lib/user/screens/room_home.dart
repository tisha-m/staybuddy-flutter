import 'package:flutter/material.dart';

import '../widgets/stay_list_view.dart';

class RoomHome extends StatelessWidget {
  const RoomHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const StayListView(
      title: 'Recommended Rooms',
      categoryFilter: 'Room',
    );
  }
}
