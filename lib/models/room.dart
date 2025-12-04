import 'package:flutter/material.dart';

enum RoomStatus { ready, occupied, cleaning }

extension RoomStatusX on RoomStatus {
  String get label {
    switch (this) {
      case RoomStatus.ready:
        return 'Ready';
      case RoomStatus.occupied:
        return 'Occupied';
      case RoomStatus.cleaning:
        return 'Cleaning';
    }
  }

  Color get color {
    switch (this) {
      case RoomStatus.ready:
        return const Color(0xFF2D6A4F);
      case RoomStatus.occupied:
        return const Color(0xFF1D4ED8);
      case RoomStatus.cleaning:
        return const Color(0xFFD97706);
    }
  }

  static RoomStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'ready':
        return RoomStatus.ready;
      case 'occupied':
        return RoomStatus.occupied;
      case 'cleaning':
        return RoomStatus.cleaning;
      default:
        return RoomStatus.ready;
    }
  }

  String get dbValue {
    switch (this) {
      case RoomStatus.ready:
        return 'ready';
      case RoomStatus.occupied:
        return 'occupied';
      case RoomStatus.cleaning:
        return 'cleaning';
    }
  }
}

class Room {
  const Room({
    required this.id,
    required this.name,
    required this.apartmentId,
    required this.floor,
    required this.capacity,
    required this.nightlyRate,
    required this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String apartmentId;
  final String floor;
  final int capacity;
  final double nightlyRate;
  final RoomStatus status;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] as String,
      name: json['name'] as String,
      apartmentId: json['apartment_id'] as String,
      floor: json['floor'] as String,
      capacity: json['capacity'] as int,
      nightlyRate: (json['nightly_rate'] as num).toDouble(),
      status: RoomStatusX.fromString(json['status'] as String),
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
      'apartment_id': apartmentId,
      'floor': floor,
      'capacity': capacity,
      'nightly_rate': nightlyRate,
      'status': status.dbValue,
      'notes': notes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Room copyWith({
    String? id,
    String? name,
    String? apartmentId,
    String? floor,
    int? capacity,
    double? nightlyRate,
    RoomStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      apartmentId: apartmentId ?? this.apartmentId,
      floor: floor ?? this.floor,
      capacity: capacity ?? this.capacity,
      nightlyRate: nightlyRate ?? this.nightlyRate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Room && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Room(id: $id, name: $name, apartmentId: $apartmentId, status: $status)';
  }

  /// Validates that the apartment_id references an existing apartment
  /// Returns true if valid, false otherwise
  bool validateApartmentExists(List<String> existingApartmentIds) {
    return existingApartmentIds.contains(apartmentId);
  }
}
