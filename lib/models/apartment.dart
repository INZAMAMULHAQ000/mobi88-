import 'package:flutter/material.dart';

enum ApartmentStatus { available, occupied, maintenance }

extension ApartmentStatusX on ApartmentStatus {
  String get label {
    switch (this) {
      case ApartmentStatus.available:
        return 'Available';
      case ApartmentStatus.occupied:
        return 'Occupied';
      case ApartmentStatus.maintenance:
        return 'Maintenance';
    }
  }

  Color get color {
    switch (this) {
      case ApartmentStatus.available:
        return const Color(0xFF2D6A4F);
      case ApartmentStatus.occupied:
        return const Color(0xFF1D4ED8);
      case ApartmentStatus.maintenance:
        return const Color(0xFFD97706);
    }
  }

  static ApartmentStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return ApartmentStatus.available;
      case 'occupied':
        return ApartmentStatus.occupied;
      case 'maintenance':
        return ApartmentStatus.maintenance;
      default:
        return ApartmentStatus.available;
    }
  }

  String get dbValue {
    switch (this) {
      case ApartmentStatus.available:
        return 'available';
      case ApartmentStatus.occupied:
        return 'occupied';
      case ApartmentStatus.maintenance:
        return 'maintenance';
    }
  }
}

class Apartment {
  const Apartment({
    required this.id,
    required this.name,
    required this.address,
    required this.bedrooms,
    required this.monthlyRent,
    required this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String address;
  final int bedrooms;
  final double monthlyRent;
  final ApartmentStatus status;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      bedrooms: json['bedrooms'] as int,
      monthlyRent: (json['monthly_rent'] as num).toDouble(),
      status: ApartmentStatusX.fromString(json['status'] as String),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'bedrooms': bedrooms,
      'monthly_rent': monthlyRent,
      'status': status.dbValue,
      'notes': notes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Apartment copyWith({
    String? id,
    String? name,
    String? address,
    int? bedrooms,
    double? monthlyRent,
    ApartmentStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Apartment(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      bedrooms: bedrooms ?? this.bedrooms,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Apartment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Apartment(id: $id, name: $name, status: $status)';
  }
}
