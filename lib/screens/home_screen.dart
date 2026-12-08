import 'package:flutter/material.dart';

import '../data/demo_store.dart';
import '../models/models.dart';
import '../shared/widgets.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Tab {
  final String label;
  final IconData icon;
  final Widget screen;
  const _Tab(this.label, this.icon, this.screen);
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  List<_Tab> tabsFor(Role r) => switch (r) {
    Role.client => [
      _Tab('Inicio', Icons.home_outlined, const ClientDashboard()),
      _Tab('Catálogo', Icons.storefront_outlined, const CatalogScreen()),
      _Tab('Carrito', Icons.shopping_cart_outlined, const CartScreen()),
      _Tab('Pedidos', Icons.receipt_long_outlined, const OrdersScreen()),
      _Tab('Más', Icons.person_outline, const ClientMoreScreen()),
    ],
    Role.staff => [
      _Tab('Panel', Icons.dashboard_outlined, const StaffDashboard()),
      _Tab('Pedidos', Icons.receipt_long_outlined, const OrdersScreen()),
      _Tab(
        'Productos',
        Icons.inventory_2_outlined,
        const CatalogScreen(manage: true),
      ),
      _Tab('Categorías', Icons.category_outlined, const CategoriesScreen()),
      _Tab('Reparto', Icons.local_shipping_outlined, const AssignmentsScreen()),
    ],
    Role.courier => [
      _Tab('Panel', Icons.dashboard_outlined, const CourierDashboard()),
      _Tab(
        'Entregas',
        Icons.local_shipping_outlined,
        const DeliveryListScreen(),
      ),
      _Tab('Perfil', Icons.person_outline, const ProfileScreen()),
    ],
    Role.admin => [
      _Tab('Panel', Icons.dashboard_outlined, const AdminDashboard()),
      _Tab('Pedidos', Icons.receipt_long_outlined, const OrdersScreen()),
      _Tab(
        'Productos',
        Icons.inventory_2_outlined,
        const CatalogScreen(manage: true),
      ),
      _Tab('Más', Icons.settings_outlined, const AdminMoreScreen()),
    ],
  };
  void logout() {
    DemoStore.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    final user = store.user;
    if (user == null) return const LoginScreen();
    final tabs = tabsFor(user.role);
    if (index >= tabs.length) index = 0;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Expendio Dolores · ${user.role.label}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                user.name,
                style: const TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Notificaciones',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
              icon: Badge(
                label: Text(
                  '${store.notifications.where((n) => !n.read).length}',
                ),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: logout,
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: IndexedStack(
          index: index,
          children: tabs.map((t) => t.screen).toList(),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: tabs
              .map(
                (t) =>
                    NavigationDestination(icon: Icon(t.icon), label: t.label),
              )
              .toList(),
        ),
      ),
    );
  }
}

class ClientDashboard extends StatelessWidget {
  const ClientDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final s = DemoStore.instance;
    final active = s.visibleOrders
        .where(
          (o) => ![
            OrderStatus.delivered,
            OrderStatus.incomplete,
            OrderStatus.cancelled,
          ].contains(o.status),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Heading(
          '¡Bienvenido!',
          'Tu expendio local, ahora desde el móvil.',
        ),
        const SizedBox(height: 14),
        _metric('Pedidos activos', '${active.length}', Icons.receipt_long),
        if (active.isNotEmpty) ...[
          const SizedBox(height: 8),
          OrderTile(
            order: active.first,
            onTap: () => _openOrder(context, active.first),
          ),
        ],
        const SizedBox(height: 12),
        _NavCard(
          'Explorar catálogo',
          'Consulta productos y disponibilidad',
          Icons.storefront,
          () => _go(context, 1),
        ),
        _NavCard(
          'Mi carrito',
          '${s.cart.values.fold<int>(0, (a, b) => a + b)} artículos',
          Icons.shopping_cart,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
        ),
        _NavCard(
          'Mis direcciones',
          '${s.addresses.length} guardadas',
          Icons.location_on_outlined,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddressesScreen()),
          ),
        ),
        _NavCard(
          'Notificaciones',
          'Avisos de tus pedidos',
          Icons.notifications_outlined,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          ),
        ),
      ],
    );
  }
}

void _go(BuildContext context, int i) {
  final state = context.findAncestorStateOfType<_HomeScreenState>();
  if (state != null) state.setState(() => state.index = i);
}

void _openOrder(BuildContext context, DemoOrder o) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
);

class CatalogScreen extends StatefulWidget {
  final bool manage;
  const CatalogScreen({super.key, this.manage = false});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final search = TextEditingController();
  String category = 'Todos';
  bool onlyAvailable = false;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final s = DemoStore.instance;
      final cats = [
        'Todos',
        ...s.categories.where((c) => c.active).map((c) => c.name),
      ];
      if (!cats.contains(category)) category = 'Todos';
      final list = s.products
          .where(
            (p) =>
                p.active &&
                (category == 'Todos' || p.category == category) &&
                p.name.toLowerCase().contains(search.text.toLowerCase()) &&
                (!onlyAvailable || p.available),
          )
          .toList();
      return Scaffold(
        appBar: widget.manage
            ? AppBar(
                title: const Text('Administrar productos'),
                actions: [
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductFormScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    tooltip: 'Crear producto',
                  ),
                ],
              )
            : null,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Heading(
                      widget.manage ? 'Catálogo y productos' : 'Catálogo',
                      widget.manage
                          ? 'Crea, edita o desactiva productos.'
                          : 'Busca productos y revisa su disponibilidad.',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Buscar productos...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: cats
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(c),
                                  selected: category == c,
                                  onSelected: (_) =>
                                      setState(() => category = c),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Solo disponibles'),
                      value: onlyAvailable,
                      onChanged: (v) =>
                          setState(() => onlyAvailable = v ?? false),
                    ),
                    Text(
                      '${list.length} productos',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ]),
                ),
              ),
              if (list.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No hay productos que coincidan.'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final p = list[i];
                      return _ProductCard(
                        product: p,
                        manage: widget.manage,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(productId: p.id),
                          ),
                        ),
                      );
                    }, childCount: list.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: .62,
                        ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      );
    },
  );
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool manage;
  final VoidCallback onTap;
  const _ProductCard({
    required this.product,
    required this.manage,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              color: product.color,
              child: Icon(
                product.icon,
                size: 48,
                color: const Color(0xFF7A6045),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  product.category,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
                Text(
                  product.available ? 'Disponible' : 'No disponible',
                  style: TextStyle(
                    color: product.available ? Colors.green : Colors.red,
                    fontSize: 10,
                  ),
                ),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: blue,
                  ),
                ),
                if (manage)
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Editar',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductFormScreen(product: product),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                      ),
                      IconButton(
                        tooltip: product.active ? 'Desactivar' : 'Activar',
                        onPressed: () {
                          DemoStore.instance.toggleProductActive(product);
                        },
                        icon: Icon(
                          product.active
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                        ),
                      ),
                    ],
                  )
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: product.available
                          ? () {
                              DemoStore.instance.add(product);
                              feedback(
                                context,
                                'Producto agregado al carrito.',
                              );
                            }
                          : null,
                      icon: const Icon(Icons.add_shopping_cart),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ProductDetailScreen extends StatelessWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  Widget build(BuildContext context) {
    final p = DemoStore.instance.products.firstWhere((p) => p.id == productId);
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del producto')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: p.color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(p.icon, size: 90, color: const Color(0xFF7A6045)),
          ),
          const SizedBox(height: 18),
          Text(
            p.name,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
          Text(p.category, style: const TextStyle(color: muted)),
          const SizedBox(height: 8),
          Text(p.description),
          Text('Presentación: ${p.presentation}'),
          const SizedBox(height: 10),
          Text(
            '\$${p.price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 24,
              color: blue,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(p.available ? 'Disponible' : 'No disponible'),
          const SizedBox(height: 18),
          PrimaryButton(
            text: 'Agregar al carrito',
            icon: Icons.add_shopping_cart,
            onPressed:
                p.available &&
                    p.active &&
                    DemoStore.instance.user?.role == Role.client
                ? () {
                    DemoStore.instance.add(p);
                    feedback(context, 'Producto agregado al carrito.');
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.product?.name ?? '');
  late final desc = TextEditingController(
    text: widget.product?.description ?? '',
  );
  late final price = TextEditingController(
    text: widget.product?.price.toString() ?? '',
  );
  late final presentation = TextEditingController(
    text: widget.product?.presentation ?? 'Paquete',
  );
  late String category =
      widget.product?.category ?? DemoStore.instance.categories.first.name;
  late bool available = widget.product?.available ?? true;
  @override
  void dispose() {
    name.dispose();
    desc.dispose();
    price.dispose();
    presentation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.product == null ? 'Nuevo producto' : 'Editar producto',
      ),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Campo obligatorio' : null,
          ),
          TextFormField(
            controller: desc,
            decoration: const InputDecoration(labelText: 'Descripción'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Campo obligatorio' : null,
          ),
          TextFormField(
            controller: price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Precio'),
            validator: (v) =>
                double.tryParse(v ?? '') == null || double.parse(v!) < 0
                ? 'Precio inválido'
                : null,
          ),
          TextFormField(
            controller: presentation,
            decoration: const InputDecoration(labelText: 'Presentación'),
          ),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: DemoStore.instance.categories
                .where((c) => c.active)
                .map(
                  (c) => DropdownMenuItem(value: c.name, child: Text(c.name)),
                )
                .toList(),
            onChanged: (v) => setState(() => category = v ?? category),
          ),
          SwitchListTile(
            title: const Text('Disponible para venta'),
            value: available,
            onChanged: (v) => setState(() => available = v),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            text: 'Guardar producto',
            onPressed: () {
              if (!form.currentState!.validate()) return;
              final old = widget.product;
              DemoStore.instance.saveProduct(
                Product(
                  id: old?.id ?? DemoStore.instance.nextProductId(),
                  name: name.text.trim(),
                  category: category,
                  presentation: presentation.text.trim(),
                  description: desc.text.trim(),
                  price: double.parse(price.text),
                  icon: old?.icon ?? Icons.bakery_dining,
                  color: old?.color ?? const Color(0xFFE9D5B5),
                  available: available,
                  active: old?.active ?? true,
                ),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String type = 'Entrega a domicilio';
  String? selectedAddress;
  final address = TextEditingController();
  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final s = DemoStore.instance;
      final items = s.cart.entries
          .map((e) => (s.products.firstWhere((p) => p.id == e.key), e.value))
          .toList();
      final subtotal = items.fold<double>(
        0,
        (sum, e) => sum + e.$1.price * e.$2,
      );
      final shipping = type == 'Entrega a domicilio' ? 15.0 : 0.0;
      final addresses = s.addresses;
      if (selectedAddress != null &&
          !addresses.any((a) => a.id == selectedAddress)) {
        selectedAddress = null;
      }
      return Scaffold(
        appBar: AppBar(
          title: const Text('Carrito'),
          actions: [
            if (items.isNotEmpty)
              IconButton(
                tooltip: 'Vaciar carrito',
                onPressed: () => _confirmClear(context),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Heading(
              'Tu pedido',
              'Revisa cantidades y confirma la modalidad de entrega.',
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('El carrito está vacío.')),
              )
            else
              ...items.map(
                (e) => Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(e.$1.name),
                    subtitle: Text(
                      '\$${e.$1.price.toStringAsFixed(2)} c/u · Importe \$${(e.$1.price * e.$2).toStringAsFixed(2)}',
                    ),
                    trailing: SizedBox(
                      width: 112,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => s.quantity(e.$1.id, e.$2 - 1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${e.$2}'),
                          IconButton(
                            onPressed: e.$1.available
                                ? () => s.quantity(e.$1.id, e.$2 + 1)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (items.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Tipo de entrega'),
                items: const [
                  DropdownMenuItem(
                    value: 'Entrega a domicilio',
                    child: Text('Domicilio'),
                  ),
                  DropdownMenuItem(
                    value: 'Recoger en expendio',
                    child: Text('Recogida en establecimiento'),
                  ),
                ],
                onChanged: (v) => setState(() => type = v ?? type),
              ),
              if (type == 'Entrega a domicilio') ...[
                const SizedBox(height: 8),
                if (addresses.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedAddress,
                    decoration: const InputDecoration(
                      labelText: 'Dirección guardada',
                    ),
                    items: addresses
                        .map(
                          (a) => DropdownMenuItem(
                            value: a.id,
                            child: Text(
                              '${a.alias}: ${a.full}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => selectedAddress = v),
                  ),
                TextField(
                  controller: address,
                  decoration: InputDecoration(
                    labelText: addresses.isEmpty
                        ? 'Dirección de entrega'
                        : 'O escribe otra dirección',
                    hintText: 'Calle, número, colonia y ciudad',
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _priceLine('Subtotal', subtotal),
              _priceLine('Costo de envío', shipping),
              const Divider(),
              _priceLine('Total', subtotal + shipping, bold: true),
              const SizedBox(height: 14),
              PrimaryButton(
                text: 'Confirmar pedido',
                icon: Icons.check_circle_outline,
                onPressed: () {
                  String deliveryAddress = 'Expendio Dolores';
                  if (type == 'Entrega a domicilio') {
                    final saved = addresses.where(
                      (a) => a.id == selectedAddress,
                    );
                    deliveryAddress = address.text.trim().isNotEmpty
                        ? address.text.trim()
                        : saved.isNotEmpty
                        ? saved.first.full
                        : '';
                    if (deliveryAddress.length < 8) {
                      feedback(
                        context,
                        'Selecciona una dirección guardada o escribe una dirección completa.',
                        error: true,
                      );
                      return;
                    }
                  }
                  final o = s.createOrder(type, deliveryAddress);
                  if (o == null) {
                    feedback(
                      context,
                      'No hay productos disponibles en el carrito.',
                      error: true,
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(orderId: o.id),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      );
    },
  );
  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text('Se quitarán todos los productos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
    if (ok == true) DemoStore.instance.clearCart();
  }
}

Widget _priceLine(String title, double value, {bool bold = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
        ),
      ),
      Text(
        '\$${value.toStringAsFixed(2)}',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
          color: bold ? blue : null,
          fontSize: bold ? 18 : 14,
        ),
      ),
    ],
  ),
);

class OrdersScreen extends StatefulWidget {
  final bool historyOnly;
  const OrdersScreen({super.key, this.historyOnly = false});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String status = 'Todos';
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final u = DemoStore.instance.user!;
      var list = DemoStore.instance.visibleOrders;
      if (widget.historyOnly) {
        list = list
            .where(
              (o) => [
                OrderStatus.delivered,
                OrderStatus.incomplete,
                OrderStatus.cancelled,
              ].contains(o.status),
            )
            .toList();
      }
      if (status != 'Todos') {
        list = list.where((o) => o.status.label == status).toList();
      }
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.historyOnly ? 'Historial' : 'Pedidos'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Heading(
              widget.historyOnly ? 'Historial de pedidos' : 'Pedidos',
              u.role == Role.client
                  ? 'Consulta solo tus pedidos.'
                  : 'Pedidos visibles para ${u.role.label}.',
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(
                labelText: 'Filtrar por estado',
              ),
              items: [
                'Todos',
                ...OrderStatus.values.map((s) => s.label),
              ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => status = v ?? 'Todos'),
            ),
            const SizedBox(height: 8),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay pedidos para mostrar.'),
              )
            else
              ...list.map(
                (o) => OrderTile(
                  order: o,
                  showCustomer: u.role != Role.client,
                  onTap: () => _openOrder(context, o),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final s = DemoStore.instance;
      final found = s.orders.where((o) => o.id == orderId);
      if (found.isEmpty) {
        return const Scaffold(
          body: Center(child: Text('Pedido no disponible')),
        );
      }
      final o = found.first;
      final u = s.user!;
      final canManage = u.role == Role.staff || u.role == Role.admin;
      final canDeliver = u.role == Role.courier && o.courierId == u.id;
      final canSee = u.role != Role.client || o.customerId == u.id;
      if (!canSee) {
        return const Scaffold(
          body: Center(
            child: Text('No tienes permiso para consultar este pedido.'),
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(title: Text('Pedido ${o.id}')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.white,
              child: ListTile(
                title: Text(
                  o.id,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: Text(
                  '${o.customerName}\n${o.deliveryType}\n${o.address}\n${o.createdAt}',
                ),
                isThreeLine: true,
                trailing: StatusPill(o.status),
              ),
            ),
            const Heading('Productos', 'Detalle e importes del pedido'),
            ...o.lines.map(
              (l) => ListTile(
                title: Text('${l.name} × ${l.quantity}'),
                subtitle: Text('\$${l.price.toStringAsFixed(2)} c/u'),
                trailing: Text('\$${l.subtotal.toStringAsFixed(2)}'),
              ),
            ),
            _priceLine('Subtotal', o.subtotal),
            _priceLine('Envío', o.shipping),
            _priceLine('Total', o.total, bold: true),
            const SizedBox(height: 12),
            const Heading(
              'Historial de estados',
              'Registro local de los cambios',
            ),
            ...o.history.map(
              (h) => ListTile(
                leading: const Icon(Icons.history),
                title: Text(h.current.label),
                subtitle: Text('${h.date}\n${h.comment}'),
              ),
            ),
            if (canManage) ...[
              const SizedBox(height: 12),
              const Heading(
                'Administrar pedido',
                'Solo se permiten transiciones válidas.',
              ),
              DropdownButtonFormField<OrderStatus>(
                key: ValueKey(o.status),
                initialValue: o.status,
                items:
                    {
                          o.status,
                          ...OrderStatus.values.where(
                            (st) => s.transitionAllowed(o.status, st),
                          ),
                        }
                        .map(
                          (st) => DropdownMenuItem(
                            value: st,
                            child: Text(st.label),
                          ),
                        )
                        .toList(),
                onChanged: (st) {
                  if (st != null) {
                    s.updateStatus(o, st);
                    feedback(context, 'Estado actualizado.');
                  }
                },
              ),
              if (u.role == Role.admin || u.role == Role.staff)
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AssignmentFormScreen(order: o),
                    ),
                  ),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Asignar repartidor'),
                ),
            ],
            if (canDeliver) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                text: 'Registrar salida / En camino',
                icon: Icons.local_shipping_outlined,
                onPressed: () {
                  o.departureAt = DateTime.now();
                  s.updateStatus(
                    o,
                    OrderStatus.inDelivery,
                    comment: 'Salida registrada por repartidor',
                  );
                },
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                text: 'Cerrar entrega',
                icon: Icons.check_circle_outline,
                onPressed: () => _closeDelivery(context, o),
              ),
            ],
            if (o.deliveryResult != null)
              Card(
                child: ListTile(
                  title: Text('Resultado: ${o.deliveryResult}'),
                  subtitle: Text(
                    'Observación: ${o.note ?? 'Ninguna'}\nTipo: ${o.observationType ?? 'N/A'}\nEvidencia descrita: ${o.evidenceDescription ?? 'No adjunta'}\nSalida: ${o.departureAt ?? 'No registrada'}\nEntrega: ${o.deliveredAt ?? 'No registrada'}',
                  ),
                ),
              ),
            const SizedBox(height: 8),
            const Text(
              'Datos temporales: se conservan mientras la aplicación permanece abierta.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _closeDelivery(BuildContext context, DemoOrder o) async {
  String result = 'ENTREGADA', type = 'OTRO';
  final note = TextEditingController(), evidence = TextEditingController();
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: const Text('Cierre de entrega'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: result,
                items:
                    const [
                          'ENTREGADA',
                          'NO_ENTREGADA',
                          'INCOMPLETA',
                          'RECHAZADA',
                        ]
                        .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                        .toList(),
                onChanged: (v) => set(() => result = v ?? result),
              ),
              DropdownButtonFormField<String>(
                initialValue: type,
                items:
                    const [
                          'CLIENTE_AUSENTE',
                          'DIRECCION_INCORRECTA',
                          'PRODUCTO_DAÑADO',
                          'OTRO',
                        ]
                        .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                        .toList(),
                onChanged: (v) => set(() => type = v ?? type),
              ),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Observaciones'),
              ),
              TextField(
                controller: evidence,
                decoration: const InputDecoration(
                  labelText: 'Descripción de evidencia (opcional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
  if (res == true) {
    DemoStore.instance.recordDelivery(
      o,
      result,
      note.text,
      observationType: type,
      evidence: evidence.text,
    );
    feedback(
      context,
      'Cierre registrado. La foto no se adjunta en esta versión.',
    );
  }
  note.dispose();
  evidence.dispose();
}

class DeliveryListScreen extends StatelessWidget {
  const DeliveryListScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final orders = DemoStore.instance.visibleOrders;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Heading(
            'Mis entregas',
            'Abre una entrega para consultar la dirección y actualizar el estado.',
          ),
          const SizedBox(height: 10),
          if (orders.isEmpty)
            const Text('No hay entregas asignadas.')
          else
            ...orders.map(
              (o) => OrderTile(
                order: o,
                showCustomer: true,
                onTap: () => _openOrder(context, o),
              ),
            ),
        ],
      );
    },
  );
}

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final list = DemoStore.instance.orders
          .where(
            (o) =>
                o.deliveryType == 'Entrega a domicilio' &&
                ![
                  OrderStatus.delivered,
                  OrderStatus.cancelled,
                ].contains(o.status),
          )
          .toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Asignaciones de reparto')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Heading(
              'Pedidos por asignar',
              'Asigna o cambia el repartidor de cada pedido a domicilio.',
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              const Text('No hay pedidos pendientes de asignación.')
            else
              ...list.map(
                (o) => Card(
                  color: Colors.white,
                  child: ListTile(
                    title: Text(o.id),
                    subtitle: Text(
                      '${o.customerName}\n${o.courierId == null ? 'Sin asignar' : (DemoStore.instance.users.where((u) => u.id == o.courierId).isEmpty ? 'Repartidor' : DemoStore.instance.users.firstWhere((u) => u.id == o.courierId).name)} · ${o.status.label}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AssignmentFormScreen(order: o),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class AssignmentFormScreen extends StatefulWidget {
  final DemoOrder order;
  const AssignmentFormScreen({super.key, required this.order});
  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  late String? courier = widget.order.courierId;
  final note = TextEditingController();
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final couriers = DemoStore.instance.users
        .where(
          (u) => u.role == Role.courier && u.status == AccountStatus.active,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Asignar repartidor')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text('Pedido ${widget.order.id}'),
          Text(widget.order.address),
          DropdownButtonFormField<String?>(
            initialValue: courier,
            decoration: const InputDecoration(labelText: 'Repartidor'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Sin asignar'),
              ),
              ...couriers.map(
                (u) =>
                    DropdownMenuItem<String?>(value: u.id, child: Text(u.name)),
              ),
            ],
            onChanged: (v) => setState(() => courier = v),
          ),
          TextField(
            controller: note,
            decoration: const InputDecoration(labelText: 'Observaciones'),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            text: 'Guardar asignación',
            onPressed: () {
              DemoStore.instance.assignCourier(
                widget.order,
                courier,
                note: note.text,
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
            ),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Heading(
            'Categorías',
            'Las categorías asociadas a productos se desactivan, no se borran.',
          ),
          ...DemoStore.instance.categories.map(
            (c) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text(c.name),
                subtitle: Text(
                  '${c.description}\n${DemoStore.instance.products.where((p) => p.category == c.name && p.active).length} productos · ${c.active ? 'Activa' : 'Inactiva'}',
                ),
                isThreeLine: true,
                leading: const Icon(Icons.category_outlined),
                trailing: Wrap(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryFormScreen(category: c),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      onPressed: () {
                        DemoStore.instance.toggleCategoryActive(c);
                      },
                      icon: Icon(
                        c.active
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class CategoryFormScreen extends StatefulWidget {
  final ProductCategory? category;
  const CategoryFormScreen({super.key, this.category});
  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.category?.name ?? '');
  late final desc = TextEditingController(
    text: widget.category?.description ?? '',
  );
  @override
  void dispose() {
    name.dispose();
    desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.category == null ? 'Nueva categoría' : 'Editar categoría',
      ),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Campo obligatorio' : null,
          ),
          TextField(
            controller: desc,
            decoration: const InputDecoration(labelText: 'Descripción'),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            text: 'Guardar categoría',
            onPressed: () {
              if (!form.currentState!.validate()) return;
              DemoStore.instance.saveCategory(
                ProductCategory(
                  id:
                      widget.category?.id ??
                      DemoStore.instance.nextCategoryId(),
                  name: name.text.trim(),
                  description: desc.text.trim(),
                  active: widget.category?.active ?? true,
                ),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );
}

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Mis direcciones'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddressFormScreen()),
            ),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Heading(
            'Direcciones guardadas',
            'Selecciona una dirección al confirmar tu pedido.',
          ),
          if (DemoStore.instance.addresses.isEmpty)
            const Text('Todavía no hay direcciones guardadas.'),
          ...DemoStore.instance.addresses.map(
            (a) => Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(
                  a.primary ? Icons.star : Icons.location_on_outlined,
                ),
                title: Text('${a.alias}${a.primary ? ' · Principal' : ''}'),
                subtitle: Text(a.full),
                trailing: Wrap(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddressFormScreen(address: a),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      onPressed: () => DemoStore.instance.deleteAddress(a),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class AddressFormScreen extends StatefulWidget {
  final SavedAddress? address;
  const AddressFormScreen({super.key, this.address});
  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final form = GlobalKey<FormState>();
  late final alias = TextEditingController(text: widget.address?.alias ?? '');
  late final street = TextEditingController(text: widget.address?.street ?? '');
  late final number = TextEditingController(text: widget.address?.number ?? '');
  late final neighborhood = TextEditingController(
    text: widget.address?.neighborhood ?? '',
  );
  late final city = TextEditingController(
    text: widget.address?.city ?? 'Dolores Hidalgo',
  );
  late final postal = TextEditingController(
    text: widget.address?.postalCode ?? '',
  );
  late bool primary = widget.address?.primary ?? false;
  @override
  void dispose() {
    for (final c in [alias, street, number, neighborhood, city, postal]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.address == null ? 'Nueva dirección' : 'Editar dirección',
      ),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          for (final x in [
            (alias, 'Alias'),
            (street, 'Calle'),
            (number, 'Número'),
            (neighborhood, 'Colonia'),
            (city, 'Ciudad'),
            (postal, 'Código postal'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextFormField(
                controller: x.$1,
                decoration: InputDecoration(labelText: x.$2),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Campo obligatorio' : null,
              ),
            ),
          const Text(
            'La ubicación en mapa no está disponible sin un servicio de mapas.',
          ),
          SwitchListTile(
            title: const Text('Dirección principal'),
            value: primary,
            onChanged: (v) => setState(() => primary = v),
          ),
          PrimaryButton(
            text: 'Guardar dirección',
            onPressed: () {
              if (!form.currentState!.validate()) return;
              DemoStore.instance.saveAddress(
                SavedAddress(
                  id: widget.address?.id ?? DemoStore.instance.nextAddressId(),
                  alias: alias.text.trim(),
                  street: street.text.trim(),
                  number: number.text.trim(),
                  neighborhood: neighborhood.text.trim(),
                  city: city.text.trim(),
                  postalCode: postal.text.trim(),
                  primary: primary,
                ),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Heading(
            'Avisos',
            'Se generan localmente al registrar pedidos y cambiar estados.',
          ),
          if (DemoStore.instance.notifications.isEmpty)
            const Text('No hay notificaciones.'),
          ...DemoStore.instance.notifications.map(
            (n) => Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(
                  n.read
                      ? Icons.notifications_none
                      : Icons.notifications_active,
                  color: n.read ? muted : blue,
                ),
                title: Text(n.title),
                subtitle: Text('${n.message}\n${n.date}'),
                isThreeLine: true,
                trailing: n.read
                    ? const Icon(Icons.done, color: Colors.green)
                    : TextButton(
                        onPressed: () => DemoStore.instance.markRead(n),
                        child: const Text('Leída'),
                      ),
                onTap: () {
                  DemoStore.instance.markRead(n);
                  if (DemoStore.instance.orders.any((o) => o.id == n.orderId)) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(orderId: n.orderId),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class ClientMoreScreen extends StatelessWidget {
  const ClientMoreScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Heading('Mi cuenta', 'Perfil, direcciones y avisos.'),
      _NavCard(
        'Perfil',
        'Datos de la sesión',
        Icons.person,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
      ),
      _NavCard(
        'Direcciones',
        'Administrar direcciones guardadas',
        Icons.location_on,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddressesScreen()),
        ),
      ),
      _NavCard(
        'Notificaciones',
        'Consultar avisos',
        Icons.notifications,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        ),
      ),
    ],
  );
}

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Heading('Administración', 'Gestión local del prototipo.'),
      _NavCard(
        'Usuarios',
        'Consultar y administrar cuentas de demostración',
        Icons.people,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const UsersScreen()),
        ),
      ),
      _NavCard(
        'Categorías',
        'Crear, editar y desactivar categorías',
        Icons.category,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CategoriesScreen()),
        ),
      ),
      _NavCard(
        'Asignaciones',
        'Asignar pedidos a repartidores',
        Icons.local_shipping,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AssignmentsScreen()),
        ),
      ),
      _NavCard(
        'Notificaciones',
        'Consultar avisos generados',
        Icons.notifications,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        ),
      ),
    ],
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final u = DemoStore.instance.user!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Heading('Mi perfil', 'Datos de la sesión actual.'),
        const SizedBox(height: 20),
        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
        const SizedBox(height: 12),
        Text(
          u.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        Text(u.email, textAlign: TextAlign.center),
        ListTile(title: const Text('Teléfono'), subtitle: Text(u.phone)),
        ListTile(title: const Text('Rol'), subtitle: Text(u.role.label)),
        ListTile(
          title: const Text('Estado de cuenta'),
          subtitle: Text(u.status.label),
        ),
        const Text(
          'Las contraseñas de las cuentas demo están en memoria y no son seguras para producción.',
        ),
      ],
    );
  }
}

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UserFormScreen()),
            ),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Heading(
            'Usuarios y perfiles',
            'Las cuentas creadas aquí solo viven en memoria.',
          ),
          ...DemoStore.instance.users.map(
            (u) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text(u.name),
                subtitle: Text(
                  '${u.email}\n${u.phone} · ${u.role.label} · ${u.status.label}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => UserFormScreen(user: u)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class UserFormScreen extends StatefulWidget {
  final DemoUser? user;
  const UserFormScreen({super.key, this.user});
  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.user?.name ?? '');
  late final email = TextEditingController(text: widget.user?.email ?? '');
  late final phone = TextEditingController(text: widget.user?.phone ?? '');
  final pass = TextEditingController();
  late Role role = widget.user?.role ?? Role.client;
  late AccountStatus status = widget.user?.status ?? AccountStatus.active;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.user == null ? 'Crear usuario' : 'Editar usuario'),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) =>
                v == null || v.trim().length < 3 ? 'Nombre inválido' : null,
          ),
          TextFormField(
            controller: phone,
            decoration: const InputDecoration(labelText: 'Teléfono'),
          ),
          TextFormField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Correo'),
            validator: (v) =>
                v == null || !v.contains('@') ? 'Correo inválido' : null,
          ),
          DropdownButtonFormField<Role>(
            initialValue: role,
            decoration: const InputDecoration(labelText: 'Rol'),
            items: Role.values
                .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                .toList(),
            onChanged: (v) => setState(() => role = v ?? role),
          ),
          DropdownButtonFormField<AccountStatus>(
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Estado'),
            items: AccountStatus.values
                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                .toList(),
            onChanged: (v) => setState(() => status = v ?? status),
          ),
          TextField(
            controller: pass,
            obscureText: true,
            decoration: InputDecoration(
              labelText: widget.user == null
                  ? 'Contraseña inicial'
                  : 'Nueva contraseña (opcional)',
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            text: 'Guardar usuario',
            onPressed: () {
              if (!form.currentState!.validate()) return;
              final old = widget.user;
              final emailTaken = DemoStore.instance.users.any(
                (u) =>
                    u.email.toLowerCase() == email.text.trim().toLowerCase() &&
                    u.id != old?.id,
              );
              if (emailTaken) {
                feedback(
                  context,
                  'Ya existe una cuenta con ese correo.',
                  error: true,
                );
                return;
              }
              final user =
                  old ??
                  DemoUser(
                    id: 'u-local-${DateTime.now().microsecondsSinceEpoch}',
                    name: name.text.trim(),
                    email: email.text.trim(),
                    phone: phone.text.trim(),
                    role: role,
                  );
              user.name = name.text.trim();
              user.email = email.text.trim();
              user.phone = phone.text.trim();
              user.role = role;
              user.status = status;
              if (pass.text.isNotEmpty) user.password = pass.text;
              DemoStore.instance.saveUser(user);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );
}

class StaffDashboard extends StatelessWidget {
  const StaffDashboard({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final s = DemoStore.instance;
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Heading(
            'Panel del expendio',
            'Resumen de pedidos y operación.',
          ),
          _metric('Pedidos', '${s.orders.length}', Icons.receipt_long),
          _metric(
            'Pendientes',
            '${s.orders.where((o) => o.status == OrderStatus.pending).length}',
            Icons.pending_actions,
          ),
          _metric(
            'En preparación',
            '${s.orders.where((o) => o.status == OrderStatus.preparing).length}',
            Icons.inventory_2,
          ),
          _NavCard(
            'Asignaciones',
            'Revisar pedidos a domicilio',
            Icons.local_shipping,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AssignmentsScreen()),
            ),
          ),
        ],
      );
    },
  );
}

class CourierDashboard extends StatelessWidget {
  const CourierDashboard({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final os = DemoStore.instance.visibleOrders;
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Heading(
            'Panel del repartidor',
            'Consulta y actualiza tus entregas asignadas.',
          ),
          _metric('Asignadas', '${os.length}', Icons.local_shipping),
          _metric(
            'Pendientes',
            '${os.where((o) => ![OrderStatus.delivered, OrderStatus.incomplete, OrderStatus.cancelled].contains(o.status)).length}',
            Icons.pending_actions,
          ),
          ...os
              .take(3)
              .map(
                (o) => OrderTile(
                  order: o,
                  showCustomer: true,
                  onTap: () => _openOrder(context, o),
                ),
              ),
        ],
      );
    },
  );
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoStore.instance,
    builder: (context, _) {
      final s = DemoStore.instance;
      final today = s.orders
          .where(
            (o) =>
                o.createdAt.day == DateTime.now().day &&
                o.createdAt.month == DateTime.now().month &&
                o.createdAt.year == DateTime.now().year,
          )
          .toList();
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Heading('Panel administrativo', 'Indicadores de demostración.'),
          _metric('Pedidos de hoy', '${today.length}', Icons.receipt_long),
          _metric(
            'Ventas registradas',
            '\$${today.fold<double>(0, (sum, o) => sum + o.total).toStringAsFixed(2)}',
            Icons.payments_outlined,
          ),
          _metric('Usuarios', '${s.users.length}', Icons.people),
          _metric(
            'Productos activos',
            '${s.products.where((p) => p.active).length}',
            Icons.inventory_2,
          ),
          ...today
              .take(4)
              .map(
                (o) => OrderTile(
                  order: o,
                  showCustomer: true,
                  onTap: () => _openOrder(context, o),
                ),
              ),
        ],
      );
    },
  );
}

class _NavCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _NavCard(this.title, this.subtitle, this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

Widget _metric(String title, String value, IconData icon) => Card(
  color: Colors.white,
  elevation: 0,
  child: ListTile(
    leading: Icon(icon, color: blue, size: 28),
    title: Text(title, style: const TextStyle(fontSize: 12, color: muted)),
    trailing: Text(
      value,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
    ),
  ),
);
