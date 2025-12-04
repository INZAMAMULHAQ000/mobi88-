class Guest {
  const Guest({
    required this.id,
    required this.fullName,
    required this.apartment,
    this.apartmentId,
    this.roomId,
    required this.phoneNumber,
    this.email,
    required this.contractStart,
    required this.contractEnd,
    required this.monthlyRent,
    required this.securityDeposit,
    this.notes,
    this.documents = const [],
    this.payments = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String fullName;
  final String apartment; // Keep for compatibility with existing UI
  final String? apartmentId;
  final String? roomId;
  final String phoneNumber;
  final String? email;
  final DateTime contractStart;
  final DateTime contractEnd;
  final double monthlyRent;
  final double securityDeposit;
  final String? notes;
  final List<GuestDocument> documents;
  final List<PaymentRecord> payments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      apartment: json['apartment'] as String? ??
          'Unknown', // Fallback for compatibility
      apartmentId: json['apartment_id'] as String?,
      roomId: json['room_id'] as String?,
      phoneNumber: json['phone_number'] as String,
      email: json['email'] as String?,
      contractStart: DateTime.parse(json['contract_start'] as String),
      contractEnd: DateTime.parse(json['contract_end'] as String),
      monthlyRent: (json['monthly_rent'] as num).toDouble(),
      securityDeposit: (json['security_deposit'] as num).toDouble(),
      notes: json['notes'] as String?,
      documents: (json['documents'] as List<dynamic>?)
              ?.map(
                  (doc) => GuestDocument.fromJson(doc as Map<String, dynamic>))
              .toList() ??
          [],
      payments: (json['payments'] as List<dynamic>?)
              ?.map((payment) =>
                  PaymentRecord.fromJson(payment as Map<String, dynamic>))
              .toList() ??
          [],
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
      'full_name': fullName,
      'apartment_id': apartmentId,
      'room_id': roomId,
      'phone_number': phoneNumber,
      'email': email,
      'contract_start': contractStart.toIso8601String(),
      'contract_end': contractEnd.toIso8601String(),
      'monthly_rent': monthlyRent,
      'security_deposit': securityDeposit,
      'notes': notes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Guest copyWith({
    String? id,
    String? fullName,
    String? apartment,
    String? apartmentId,
    String? roomId,
    String? phoneNumber,
    String? email,
    DateTime? contractStart,
    DateTime? contractEnd,
    double? monthlyRent,
    double? securityDeposit,
    String? notes,
    List<GuestDocument>? documents,
    List<PaymentRecord>? payments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Guest(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      apartment: apartment ?? this.apartment,
      apartmentId: apartmentId ?? this.apartmentId,
      roomId: roomId ?? this.roomId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      contractStart: contractStart ?? this.contractStart,
      contractEnd: contractEnd ?? this.contractEnd,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      notes: notes ?? this.notes,
      documents: documents ?? this.documents,
      payments: payments ?? this.payments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods for UI compatibility
  double contractProgress(DateTime reference) {
    if (reference.isBefore(contractStart)) return 0;
    if (reference.isAfter(contractEnd)) return 1;
    final elapsed = reference.difference(contractStart).inDays;
    final total = contractEnd.difference(contractStart).inDays;
    return total > 0 ? elapsed / total : 0;
  }

  int daysRemaining(DateTime reference) {
    return contractEnd.difference(reference).inDays;
  }

  double get totalPaid =>
      payments.fold(0, (sum, payment) => sum + payment.amount);

  double get outstandingBalance {
    final yearDiff = contractEnd.year - contractStart.year;
    final monthDiff = contractEnd.month - contractStart.month;
    var months = yearDiff * 12 + monthDiff;
    if (contractEnd.day >= contractStart.day) months += 1;
    final contractValue = monthlyRent * (months > 0 ? months : 1);
    return contractValue > totalPaid ? contractValue - totalPaid : 0;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Guest && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Guest(id: $id, fullName: $fullName, apartmentId: $apartmentId, roomId: $roomId)';
  }

  /// Validates that the apartment_id references an existing apartment
  /// Returns true if valid or if apartmentId is null, false otherwise
  bool validateApartmentExists(List<String> existingApartmentIds) {
    if (apartmentId == null) return true; // Optional field
    return existingApartmentIds.contains(apartmentId);
  }

  /// Validates that the room_id references an existing room
  /// Returns true if valid or if roomId is null, false otherwise
  bool validateRoomExists(List<String> existingRoomIds) {
    if (roomId == null) return true; // Optional field
    return existingRoomIds.contains(roomId);
  }

  /// Validates that both apartment_id and room_id reference existing entities
  /// Returns true if both are valid (or null), false otherwise
  bool validateParentEntitiesExist({
    required List<String> existingApartmentIds,
    required List<String> existingRoomIds,
  }) {
    return validateApartmentExists(existingApartmentIds) &&
        validateRoomExists(existingRoomIds);
  }
}

class GuestDocument {
  const GuestDocument({
    required this.id,
    this.guestId,
    required this.title,
    required this.uploadedAt,
    required this.fileName,
    required this.fileExtension,
    required this.fileSize,
    this.note,
    this.fileBytes,
    this.filePath,
    this.createdAt,
  });

  final String id;
  final String? guestId;
  final String title;
  final DateTime uploadedAt;
  final String fileName;
  final String fileExtension;
  final int fileSize;
  final String? note;
  final dynamic fileBytes;
  final String? filePath;
  final DateTime? createdAt;

  GuestDocument copyWith({
    String? title,
    DateTime? uploadedAt,
    String? fileName,
    String? fileExtension,
    int? fileSize,
    String? note,
    dynamic fileBytes,
    String? filePath,
  }) {
    return GuestDocument(
      id: id,
      guestId: guestId,
      title: title ?? this.title,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      fileName: fileName ?? this.fileName,
      fileExtension: fileExtension ?? this.fileExtension,
      fileSize: fileSize ?? this.fileSize,
      note: note ?? this.note,
      fileBytes: fileBytes ?? this.fileBytes,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt,
    );
  }

  factory GuestDocument.fromJson(Map<String, dynamic> json) {
    return GuestDocument(
      id: json['id'] as String,
      guestId: json['guest_id'] as String,
      title: json['title'] as String,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
      fileName: json['file_name'] as String,
      fileExtension: json['file_extension'] as String,
      fileSize: json['file_size'] as int,
      note: json['note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'guest_id': guestId,
      'title': title,
      'uploaded_at': uploadedAt.toIso8601String(),
      'file_name': fileName,
      'file_extension': fileExtension,
      'file_size': fileSize,
      'note': note,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GuestDocument && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.guestId,
    required this.amount,
    required this.paidAt,
    required this.method,
    this.reference,
    this.createdAt,
  });

  final String id;
  final String guestId;
  final double amount;
  final DateTime paidAt;
  final String method;
  final String? reference;
  final DateTime? createdAt;

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String,
      guestId: json['guest_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidAt: DateTime.parse(json['paid_at'] as String),
      method: json['method'] as String,
      reference: json['reference'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'guest_id': guestId,
      'amount': amount,
      'paid_at': paidAt.toIso8601String(),
      'method': method,
      'reference': reference,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentRecord && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
