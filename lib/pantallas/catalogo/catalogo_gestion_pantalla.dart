import 'package:flutter/material.dart';

import 'categorias_pantalla.dart';
import 'productos_pantalla.dart';

/// Pestaña "Catálogo" del Personal y del Administrador.
class CatalogoGestionPantalla extends StatelessWidget {
  const CatalogoGestionPantalla({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 2,
    child: Column(
      children: [
        TabBar(
          tabs: [
            Tab(text: 'Productos', icon: Icon(Icons.bakery_dining_outlined)),
            Tab(text: 'Categorías', icon: Icon(Icons.category_outlined)),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              ProductosPantalla(gestion: true),
              CategoriasPantalla(),
            ],
          ),
        ),
      ],
    ),
  );
}
