import 'package:flutter/material.dart';

import '../models/models.dart';

class DemoStore extends ChangeNotifier {
  DemoStore._() {
    categories.addAll([
      ProductCategory(
        id: 'c1',
        name: 'Pan de caja',
        description: 'Pan para sándwiches y uso diario',
      ),
      ProductCategory(
        id: 'c2',
        name: 'Bollería',
        description: 'Roles y piezas de bollería',
      ),
      ProductCategory(
        id: 'c3',
        name: 'Pastelitos',
        description: 'Pan dulce empaquetado',
      ),
      ProductCategory(id: 'c4', name: 'Tostadas', description: 'Pan tostado'),
      ProductCategory(
        id: 'c5',
        name: 'Pan dulce',
        description: 'Panqués y variedades dulces',
      ),
    ]);
    orders.addAll([
      DemoOrder(
        id: 'PED-00140',
        customerId: 'u-client',
        customerName: 'Mauricio Pérez',
        deliveryType: 'Entrega a domicilio',
        address: 'Calle Hidalgo 12, Zona Centro',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        lines: [
          OrderLine(
            productId: 'p1',
            name: 'Pan Blanco Bimbo Grande 620 g',
            price: 36,
            quantity: 2,
          ),
          OrderLine(
            productId: 'p4',
            name: 'Mantecadas Bimbo sabor vainilla',
            price: 20,
            quantity: 2,
          ),
        ],
        status: OrderStatus.preparing,
        courierId: 'u-courier',
      ),
      DemoOrder(
        id: 'PED-00139',
        customerId: 'u-client',
        customerName: 'Mauricio Pérez',
        deliveryType: 'Recoger en expendio',
        address: 'Expendio Dolores',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        lines: [
          OrderLine(
            productId: 'p5',
            name: 'Roles de canela Bimbo',
            price: 13,
            quantity: 3,
          ),
        ],
        status: OrderStatus.delivered,
        courierId: 'u-courier',
        deliveryResult: 'Entregada',
        deliveredAt: DateTime.now().subtract(const Duration(hours: 20)),
      ),
    ]);
    addresses.add(
      SavedAddress(
        id: 'a1',
        alias: 'Casa',
        street: 'Calle Hidalgo',
        number: '12',
        neighborhood: 'Zona Centro',
        city: 'Dolores Hidalgo',
        postalCode: '37800',
        primary: true,
      ),
    );
    notifications.add(
      DemoNotification(
        id: 'n1',
        title: 'Pedido en preparación',
        message: 'Tu pedido PED-00140 está en preparación.',
        orderId: 'PED-00140',
        date: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    );
  }
  static final instance = DemoStore._();
  static const password = '123456';
  final users = <DemoUser>[
    DemoUser(
      id: 'u-client',
      name: 'Mauricio Pérez',
      email: 'cliente@expendiodolores.mx',
      phone: '444 123 4567',
      role: Role.client,
    ),
    DemoUser(
      id: 'u-staff',
      name: 'Luis Manuel Arteaga Cruz',
      email: 'personal@expendiodolores.mx',
      phone: '444 123 0000',
      role: Role.staff,
    ),
    DemoUser(
      id: 'u-courier',
      name: 'Alfonso Alderete',
      email: 'repartidor@expendiodolores.mx',
      phone: '444 123 1111',
      role: Role.courier,
    ),
    DemoUser(
      id: 'u-admin',
      name: 'Mau Pérez',
      email: 'admin@expendiodolores.mx',
      phone: '444 123 2222',
      role: Role.admin,
    ),
  ];
  final products = <Product>[
    Product(
      id: 'p1',
      name: 'Pan Blanco Bimbo Grande 620 g',
      category: 'Pan de caja',
      presentation: 'Bolsa 620 g',
      description: 'Pan blanco para sándwiches.',
      price: 36,
      icon: Icons.bakery_dining,
      color: Color(0xFFE9D5B5),
    ),
    Product(
      id: 'p2',
      name: 'Pan Integral Bimbo Grande',
      category: 'Pan de caja',
      presentation: 'Bolsa',
      description: 'Pan integral para el consumo diario.',
      price: 39,
      icon: Icons.grain,
      color: Color(0xFFD9C6A4),
    ),
    Product(
      id: 'p3',
      name: 'Pan Tostado Bimbo Clásico',
      category: 'Tostadas',
      presentation: 'Paquete',
      description: 'Pan tostado clásico.',
      price: 30,
      icon: Icons.breakfast_dining,
      color: Color(0xFFE8D6B4),
    ),
    Product(
      id: 'p4',
      name: 'Mantecadas Bimbo sabor vainilla',
      category: 'Pastelitos',
      presentation: 'Paquete',
      description: 'Mantecadas sabor vainilla.',
      price: 20,
      icon: Icons.cake_outlined,
      color: Color(0xFFF1D7B8),
    ),
    Product(
      id: 'p5',
      name: 'Roles de canela Bimbo',
      category: 'Bollería',
      presentation: 'Paquete 2 piezas',
      description: 'Roles con canela.',
      price: 13,
      icon: Icons.bakery_dining,
      color: Color(0xFFE8C8A1),
    ),
    Product(
      id: 'p6',
      name: 'Donas Bimbo',
      category: 'Pastelitos',
      presentation: 'Paquete',
      description: 'Donas empaquetadas.',
      price: 10,
      icon: Icons.donut_large,
      color: Color(0xFFF0D3DD),
    ),
    Product(
      id: 'p7',
      name: 'Panquecitos Bimbo con chispas de chocolate',
      category: 'Pastelitos',
      presentation: 'Paquete',
      description: 'Panquecitos con chispas.',
      price: 15,
      icon: Icons.cake,
      color: Color(0xFFDCC9ED),
    ),
    Product(
      id: 'p8',
      name: 'Rebanadas Bimbo',
      category: 'Pan dulce',
      presentation: 'Paquete',
      description: 'Rebanadas dulces empaquetadas.',
      price: 5,
      icon: Icons.inventory_2_outlined,
      color: Color(0xFFE9D5B5),
    ),
    Product(
      id: 'p9',
      name: 'Panqué Bimbo con nuez',
      category: 'Pan dulce',
      presentation: 'Paquete',
      description: 'Panqué con nuez.',
      price: 39,
      icon: Icons.cake_outlined,
      color: Color(0xFFD8C1A4),
    ),
    Product(
      id: 'p10',
      name: 'Medias Noches Bimbo',
      category: 'Pan de caja',
      presentation: 'Paquete',
      description: 'Pan para preparar hot dogs.',
      price: 48,
      icon: Icons.lunch_dining,
      color: Color(0xFFE7C79C),
    ),
    Product(
      id: 'p11',
      name: 'Conchas sabor vainilla Bimbo',
      category: 'Pan dulce',
      presentation: 'Paquete',
      description: 'Pan dulce sabor vainilla.',
      price: 18,
      icon: Icons.bakery_dining_outlined,
      color: Color(0xFFE9D5B5),
    ),
    Product(
      id: 'p12',
      name: 'Colchones sabor naranja Bimbo',
      category: 'Pan dulce',
      presentation: 'Paquete',
      description: 'Pan dulce sabor naranja.',
      price: 16,
      icon: Icons.breakfast_dining,
      color: Color(0xFFF0D2A8),
    ),
  ];
  final categories = <ProductCategory>[];
  final orders = <DemoOrder>[];
  final cart = <String, int>{};
  final addresses = <SavedAddress>[];
  final notifications = <DemoNotification>[];
  DemoUser? user;
  int _nextOrder = 142,
      _nextUser = 1,
      _nextProduct = 13,
      _nextCategory = 6,
      _nextAddress = 2,
      _nextNotification = 2;

  bool login(String email, String pass) {
    DemoUser? found;
    for (final candidate in users) {
      if (candidate.email.toLowerCase() == email.trim().toLowerCase()) {
        found = candidate;
        break;
      }
    }
    if (found == null ||
        found.password != pass ||
        found.status != AccountStatus.active) {
      return false;
    }
    user = found;
    notifyListeners();
    return true;
  }

  void logout() {
    user = null;
    cart.clear();
    notifyListeners();
  }

  bool registerClient(String name, String phone, String email, String pass) {
    if (users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase())) {
      return false;
    }
    users.add(
      DemoUser(
        id: 'u-new-${_nextUser++}',
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
        role: Role.client,
        password: pass,
      ),
    );
    notifyListeners();
    return true;
  }

  void saveUser(DemoUser user) {
    final i = users.indexWhere((u) => u.id == user.id);
    if (i < 0) {
      users.add(user);
    } else {
      users[i] = user;
    }
    notifyListeners();
  }

  void add(Product p) {
    if (!p.active || !p.available) return;
    cart.update(p.id, (n) => n + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void quantity(String id, int n) {
    if (n <= 0) {
      cart.remove(id);
    } else {
      final p = products.where((p) => p.id == id && p.active && p.available);
      if (p.isEmpty) {
        cart.remove(id);
      } else {
        cart[id] = n;
      }
    }
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  List<DemoOrder> get visibleOrders {
    final u = user;
    if (u == null) return [];
    if (u.role == Role.client) {
      return orders.where((o) => o.customerId == u.id).toList();
    }
    if (u.role == Role.courier) {
      return orders.where((o) => o.courierId == u.id).toList();
    }
    return List.unmodifiable(orders);
  }

  DemoOrder? createOrder(String type, String address) {
    if (user?.role != Role.client || cart.isEmpty) return null;
    final lines = <OrderLine>[];
    for (final e in cart.entries) {
      final matches = products.where(
        (p) => p.id == e.key && p.active && p.available,
      );
      if (matches.isEmpty) continue;
      final p = matches.first;
      lines.add(
        OrderLine(
          productId: p.id,
          name: p.name,
          price: p.price,
          quantity: e.value,
        ),
      );
    }
    if (lines.isEmpty) return null;
    final o = DemoOrder(
      id: 'PED-${_nextOrder++}',
      customerId: user!.id,
      customerName: user!.name,
      deliveryType: type,
      address: address,
      createdAt: DateTime.now(),
      lines: lines,
      status: OrderStatus.pending,
    );
    orders.insert(0, o);
    cart.clear();
    _notify(
      'Pedido registrado',
      'Tu pedido ${o.id} se registró correctamente.',
      o.id,
    );
    notifyListeners();
    return o;
  }

  bool transitionAllowed(OrderStatus from, OrderStatus to) {
    if (to == OrderStatus.cancelled) {
      return [OrderStatus.pending, OrderStatus.confirmed].contains(from);
    }
    return switch (from) {
      OrderStatus.pending => to == OrderStatus.confirmed,
      OrderStatus.confirmed => to == OrderStatus.preparing,
      OrderStatus.preparing =>
        to == OrderStatus.inDelivery || to == OrderStatus.delivered,
      OrderStatus.inDelivery =>
        to == OrderStatus.delivered || to == OrderStatus.incomplete,
      _ => false,
    };
  }

  void updateStatus(
    DemoOrder order,
    OrderStatus status, {
    String comment = '',
  }) {
    if (!transitionAllowed(order.status, status)) return;
    final old = order.status;
    order.status = status;
    order.history.add(
      StatusEvent(
        previous: old,
        current: status,
        date: DateTime.now(),
        comment: comment,
      ),
    );
    _notify(
      'Estado del pedido actualizado',
      '${order.id}: ${status.label}',
      order.id,
    );
    notifyListeners();
  }

  void assignCourier(DemoOrder order, String? courierId, {String note = ''}) {
    order.courierId = courierId;
    order.history.add(
      StatusEvent(
        previous: order.status,
        current: order.status,
        date: DateTime.now(),
        comment: courierId == null
            ? 'Asignación retirada. $note'
            : 'Repartidor asignado. $note',
      ),
    );
    notifyListeners();
  }

  void recordDelivery(
    DemoOrder order,
    String result,
    String note, {
    String observationType = 'OTRO',
    String evidence = '',
  }) {
    order.deliveryResult = result;
    order.note = note.trim().isEmpty ? null : note.trim();
    order.observationType = observationType;
    order.evidenceDescription = evidence.trim().isEmpty
        ? null
        : evidence.trim();
    order.deliveredAt = DateTime.now();
    final next = result == 'ENTREGADA'
        ? OrderStatus.delivered
        : OrderStatus.incomplete;
    if (order.status != next) {
      final old = order.status;
      order.status = next;
      order.history.add(
        StatusEvent(
          previous: old,
          current: next,
          date: DateTime.now(),
          comment: '$result${order.note == null ? '' : ': ${order.note}'}',
        ),
      );
    }
    _notify('Entrega actualizada', '${order.id}: $result', order.id);
    notifyListeners();
  }

  void _notify(String title, String message, String orderId) {
    notifications.insert(
      0,
      DemoNotification(
        id: 'n${_nextNotification++}',
        title: title,
        message: message,
        orderId: orderId,
        date: DateTime.now(),
      ),
    );
  }

  void markRead(DemoNotification n) {
    n.read = true;
    notifyListeners();
  }

  void saveAddress(SavedAddress a) {
    if (a.primary)
      for (final x in addresses) {
        x.primary = false;
      }
    final i = addresses.indexWhere((x) => x.id == a.id);
    if (i < 0) {
      addresses.add(a);
    } else {
      addresses[i] = a;
    }
    notifyListeners();
  }

  void deleteAddress(SavedAddress a) {
    addresses.remove(a);
    if (a.primary && addresses.isNotEmpty) addresses.first.primary = true;
    notifyListeners();
  }

  void saveProduct(Product p) {
    final i = products.indexWhere((x) => x.id == p.id);
    if (i < 0) {
      products.add(p);
    } else {
      products[i] = p;
    }
    notifyListeners();
  }

  void toggleProductActive(Product p) {
    p.active = !p.active;
    notifyListeners();
  }

  void toggleCategoryActive(ProductCategory c) {
    c.active = !c.active;
    notifyListeners();
  }

  String nextProductId() => 'p${_nextProduct++}';
  void saveCategory(ProductCategory c) {
    final i = categories.indexWhere((x) => x.id == c.id);
    if (i < 0) {
      categories.add(c);
    } else {
      categories[i] = c;
    }
    notifyListeners();
  }

  String nextCategoryId() => 'c${_nextCategory++}';
  String nextAddressId() => 'a${_nextAddress++}';
}
