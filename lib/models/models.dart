import 'package:flutter/material.dart';

enum Role { client, staff, courier, admin }

extension RoleText on Role {
  String get label => switch (this) {
    Role.client => 'Cliente',
    Role.staff => 'Personal',
    Role.courier => 'Repartidor',
    Role.admin => 'Administrador',
  };
}

enum AccountStatus { active, inactive, suspended }

extension AccountStatusText on AccountStatus {
  String get label => switch (this) {
    AccountStatus.active => 'Activo',
    AccountStatus.inactive => 'Inactivo',
    AccountStatus.suspended => 'Suspendido',
  };
}

class DemoUser {
  String id, name, email, phone;
  Role role;
  AccountStatus status;
  String password;
  DemoUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.status = AccountStatus.active,
    this.password = '123456',
  });
}

class Product {
  String id, name, category, presentation, description;
  double price;
  IconData icon;
  Color color;
  bool available, active;
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.presentation,
    required this.price,
    required this.icon,
    required this.color,
    this.description = '',
    this.available = true,
    this.active = true,
  });
}

class ProductCategory {
  String id, name, description;
  bool active;
  ProductCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.active = true,
  });
}

class SavedAddress {
  String id, alias, street, number, neighborhood, city, postalCode;
  bool primary;
  SavedAddress({
    required this.id,
    required this.alias,
    required this.street,
    required this.number,
    required this.neighborhood,
    required this.city,
    required this.postalCode,
    this.primary = false,
  });
  String get full => '$street $number, $neighborhood, $city, C.P. $postalCode';
}

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  inDelivery,
  delivered,
  incomplete,
  cancelled,
}

extension OrderStatusText on OrderStatus {
  String get label => switch (this) {
    OrderStatus.pending => 'Pendiente',
    OrderStatus.confirmed => 'Confirmado',
    OrderStatus.preparing => 'En preparación',
    OrderStatus.inDelivery => 'En camino',
    OrderStatus.delivered => 'Entregado',
    OrderStatus.incomplete => 'Entrega incompleta',
    OrderStatus.cancelled => 'Cancelado',
  };
}

class OrderLine {
  final String productId, name;
  final double price;
  int quantity;
  OrderLine({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });
  double get subtotal => price * quantity;
}

class StatusEvent {
  final OrderStatus? previous;
  final OrderStatus current;
  final DateTime date;
  final String comment;
  StatusEvent({
    required this.previous,
    required this.current,
    required this.date,
    this.comment = '',
  });
}

class DemoOrder {
  final String id, customerId, customerName, deliveryType, address;
  final DateTime createdAt;
  final List<OrderLine> lines;
  String? courierId;
  OrderStatus status;
  String? deliveryResult, note, observationType, evidenceDescription;
  DateTime? departureAt, deliveredAt;
  final List<StatusEvent> history;
  DemoOrder({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.deliveryType,
    required this.address,
    required this.createdAt,
    required this.lines,
    required this.status,
    this.courierId,
    this.deliveryResult,
    this.note,
    this.observationType,
    this.evidenceDescription,
    this.departureAt,
    this.deliveredAt,
    List<StatusEvent>? history,
  }) : history =
           history ??
           [
             StatusEvent(
               previous: null,
               current: status,
               date: createdAt,
               comment: 'Pedido registrado',
             ),
           ];
  double get subtotal => lines.fold(0, (s, l) => s + l.subtotal);
  double get shipping => deliveryType == 'Entrega a domicilio' ? 15.0 : 0.0;
  double get total => subtotal + shipping;
}

class DemoNotification {
  final String id, title, message, orderId;
  final DateTime date;
  bool read;
  DemoNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.orderId,
    required this.date,
    this.read = false,
  });
}
