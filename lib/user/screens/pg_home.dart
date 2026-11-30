import 'package:flutter/material.dart';

import '../widgets/stay_list_view.dart';

class PGHome extends StatelessWidget {
  const PGHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const StayListView(
      title: 'Recommended PG',
      categoryFilter: 'PG',
    );
  }
}
