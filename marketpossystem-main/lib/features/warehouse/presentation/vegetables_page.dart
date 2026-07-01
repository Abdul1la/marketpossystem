import 'package:flutter/material.dart';

import 'products_page.dart';

class VegetablesPage extends StatelessWidget {
  const VegetablesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProductsPage(onlyVegetables: true);
  }
}
