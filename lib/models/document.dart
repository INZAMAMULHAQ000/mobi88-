enum DocumentFileType {
  pdf,
  jpg,
  png,
  excel,
  word,
}

extension DocumentFileTypeX on DocumentFileType {
  String get label {
    switch (this) {
      case DocumentFileType.pdf:
        return 'PDF';
      case DocumentFileType.jpg:
        return 'JPG';
      case DocumentFileType.png:
        return 'PNG';
      case DocumentFileType.excel:
        return 'Excel';
      case DocumentFileType.word:
        return 'Word';
    }
  }

  String get extension {
    switch (this) {
      case DocumentFileType.pdf:
        return '.pdf';
      case DocumentFileType.jpg:
        return '.jpg';
      case DocumentFileType.png:
        return '.png';
      case DocumentFileType.excel:
        return '.xlsx';
      case DocumentFileType.word:
        return '.docx';
    }
  }

  List<String> get mimeTypes {
    switch (this) {
      case DocumentFileType.pdf:
        return ['application/pdf'];
      case DocumentFileType.jpg:
        return ['image/jpeg', 'image/jpg'];
      case DocumentFileType.png:
        return ['image/png'];
      case DocumentFileType.excel:
        return [
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          'application/vnd.ms-excel',
        ];
      case DocumentFileType.word:
        return [
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
          'application/msword',
        ];
    }
  }

  static DocumentFileType? fromString(String type) {
    final lowerType = type.toLowerCase();
    switch (lowerType) {
      case 'pdf':
      case 'application/pdf':
        return DocumentFileType.pdf;
      case 'jpg':
      case 'jpeg':
      case 'image/jpeg':
      case 'image/jpg':
        return DocumentFileType.jpg;
      case 'png':
      case 'image/png':
        return DocumentFileType.png;
      case 'xlsx':
      case 'xls':
      case 'excel':
      case 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
      case 'application/vnd.ms-excel':
        return DocumentFileType.excel;
      case 'docx':
      case 'doc':
      case 'word':
      case 'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
      case 'application/msword':
        return DocumentFileType.word;
      default:
        return null;
    }
  }

  static DocumentFileType? fromExtension(String filename) {
    final ext = filename.toLowerCase();
    if (ext.endsWith('.pdf')) return DocumentFileType.pdf;
    if (ext.endsWith('.jpg') || ext.endsWith('.jpeg')) {
      return DocumentFileType.jpg;
    }
    if (ext.endsWith('.png')) return DocumentFileType.png;
    if (ext.endsWith('.xlsx') || ext.endsWith('.xls')) {
      return DocumentFileType.excel;
    }
    if (ext.endsWith('.docx') || ext.endsWith('.doc')) {
      return DocumentFileType.word;
    }
    return null;
  }

  String get dbValue {
    switch (this) {
      case DocumentFileType.pdf:
        return 'pdf';
      case DocumentFileType.jpg:
        return 'jpg';
      case DocumentFileType.png:
        return 'png';
      case DocumentFileType.excel:
        return 'excel';
      case DocumentFileType.word:
        return 'word';
    }
  }
}

class Document {
  const Document({
    required this.id,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.uploadedAt,
    required this.uploadedBy,
    this.apartmentId,
    this.roomId,
    this.guestId,
    required this.storagePath,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String fileName;
  final DocumentFileType fileType;
  final int fileSize; // in bytes
  final DateTime uploadedAt;
  final String uploadedBy; // user ID
  final String? apartmentId;
  final String? roomId;
  final String? guestId;
  final String storagePath; // path in Supabase Storage
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String,
      fileName: json['file_name'] as String,
      fileType: DocumentFileTypeX.fromString(json['file_type'] as String) ??
          DocumentFileType.pdf,
      fileSize: json['file_size'] as int,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
      uploadedBy: json['uploaded_by'] as String,
      apartmentId: json['apartment_id'] as String?,
      roomId: json['room_id'] as String?,
      guestId: json['guest_id'] as String?,
      storagePath: json['storage_path'] as String,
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
      'file_name': fileName,
      'file_type': fileType.dbValue,
      'file_size': fileSize,
      'uploaded_at': uploadedAt.toIso8601String(),
      'uploaded_by': uploadedBy,
      'apartment_id': apartmentId,
      'room_id': roomId,
      'guest_id': guestId,
      'storage_path': storagePath,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Document copyWith({
    String? id,
    String? fileName,
    DocumentFileType? fileType,
    int? fileSize,
    DateTime? uploadedAt,
    String? uploadedBy,
    String? apartmentId,
    String? roomId,
    String? guestId,
    String? storagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Document(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      apartmentId: apartmentId ?? this.apartmentId,
      roomId: roomId ?? this.roomId,
      guestId: guestId ?? this.guestId,
      storagePath: storagePath ?? this.storagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Document && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Document(id: $id, fileName: $fileName, fileType: ${fileType.label})';
  }

  /// Validates that the file size is within acceptable limits (10MB)
  static bool validateFileSize(int fileSize) {
    const maxSizeBytes = 10 * 1024 * 1024; // 10MB in bytes
    return fileSize > 0 && fileSize <= maxSizeBytes;
  }

  /// Validates that the file type is supported
  static bool validateFileType(String fileTypeOrExtension) {
    return DocumentFileTypeX.fromString(fileTypeOrExtension) != null;
  }

  /// Validates that the filename is not empty or whitespace only
  static bool validateFileName(String fileName) {
    return fileName.trim().isNotEmpty;
  }

  /// Gets the file size in a human-readable format
  String get fileSizeFormatted {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Checks if this document is associated with any entity
  bool get hasEntityAssociation {
    return apartmentId != null || roomId != null || guestId != null;
  }

  /// Gets the entity type this document is associated with
  String? get entityType {
    if (apartmentId != null) return 'apartment';
    if (roomId != null) return 'room';
    if (guestId != null) return 'guest';
    return null;
  }

  /// Gets the entity ID this document is associated with
  String? get entityId {
    return apartmentId ?? roomId ?? guestId;
  }
}
