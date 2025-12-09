import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../controllers/document_controller.dart';
import '../models/document.dart';
import '../repositories/data_repository.dart';

/// Widget providing rename, download, and delete actions for documents
class DocumentActionsWidget extends StatefulWidget {
  const DocumentActionsWidget({
    super.key,
    required this.document,
    required this.controller,
    this.onActionComplete,
  });

  final Document document;
  final DocumentController controller;
  final VoidCallback? onActionComplete;

  @override
  State<DocumentActionsWidget> createState() => _DocumentActionsWidgetState();
}

class _DocumentActionsWidgetState extends State<DocumentActionsWidget> {
  bool _isLoading = false;
  String? _errorMessage;
  final DataRepository _dataRepository = DataRepository();

  /// Show rename dialog
  Future<void> _showRenameDialog() async {
    final textController = TextEditingController(text: widget.document.fileName);
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Document'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            labelText: 'File name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final newName = textController.text.trim();
              if (newName.isNotEmpty) {
                Navigator.of(context).pop(newName);
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );

    if (result != null && result != widget.document.fileName) {
      await _performRename(result);
    }
  }

  /// Perform rename operation
  Future<void> _performRename(String newName) async {
    // Validate filename
    if (newName.trim().isEmpty) {
      setState(() {
        _errorMessage = 'File name cannot be empty';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.controller.renameDocument(widget.document.id, newName);
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Document renamed to "$newName" successfully'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        
        widget.onActionComplete?.call();
      }
    } catch (e) {
      if (mounted) {
        // Extract user-friendly error message
        String errorMsg = e.toString();
        if (errorMsg.contains('Exception:')) {
          errorMsg = errorMsg.replaceFirst('Exception:', '').trim();
        }
        
        setState(() {
          _isLoading = false;
          _errorMessage = errorMsg;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Show delete confirmation dialog
  Future<void> _showDeleteDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text(
          'Are you sure you want to delete "${widget.document.fileName}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _performDelete();
    }
  }

  /// Perform delete operation
  Future<void> _performDelete() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.controller.deleteDocument(widget.document.id);
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Document deleted successfully'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        
        widget.onActionComplete?.call();
      }
    } catch (e) {
      if (mounted) {
        // Extract user-friendly error message
        String errorMsg = e.toString();
        if (errorMsg.contains('Exception:')) {
          errorMsg = errorMsg.replaceFirst('Exception:', '').trim();
        }
        
        setState(() {
          _isLoading = false;
          _errorMessage = errorMsg;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Perform download operation
  Future<void> _performDownload() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fileBytes = await widget.controller.downloadDocument(widget.document.id);
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Save file to device
        await _saveFile(fileBytes, widget.document.fileName);
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Downloaded ${widget.document.fileName} successfully'),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        
        widget.onActionComplete?.call();
      }
    } catch (e) {
      if (mounted) {
        // Extract user-friendly error message
        String errorMsg = e.toString();
        if (errorMsg.contains('Exception:')) {
          errorMsg = errorMsg.replaceFirst('Exception:', '').trim();
        }
        
        setState(() {
          _isLoading = false;
          _errorMessage = errorMsg;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Save file to device storage
  Future<void> _saveFile(Uint8List fileBytes, String fileName) async {
    if (kIsWeb) {
      // For web, trigger download
      // Note: This would require additional web-specific implementation
      // For now, we'll just show a message
      throw UnimplementedError('Web download not yet implemented');
    } else {
      // For mobile/desktop, save to downloads directory
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(fileBytes);
    }
  }

  /// Show move dialog with entity folder selection
  Future<void> _showMoveDialog() async {
    // Load entity data
    final apartments = _dataRepository.apartments;
    final rooms = _dataRepository.rooms;
    final guests = _dataRepository.guests;

    // Track selected entity
    String? selectedEntityType;
    String? selectedEntityId;

    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Move Document'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select destination folder for "${widget.document.fileName}"',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  
                  // Apartments branch
                  ExpansionTile(
                    title: const Text('Apartments'),
                    leading: const Icon(Icons.apartment),
                    children: apartments.map((apartment) {
                      final isSelected = selectedEntityType == 'apartment' && 
                                       selectedEntityId == apartment.id;
                      return ListTile(
                        title: Text(apartment.name),
                        subtitle: Text(apartment.address),
                        selected: isSelected,
                        selectedTileColor: Colors.blue.shade50,
                        onTap: () {
                          setState(() {
                            selectedEntityType = 'apartment';
                            selectedEntityId = apartment.id;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  
                  // Rooms branch
                  ExpansionTile(
                    title: const Text('Rooms'),
                    leading: const Icon(Icons.meeting_room),
                    children: rooms.map((room) {
                      final isSelected = selectedEntityType == 'room' && 
                                       selectedEntityId == room.id;
                      final apartment = _dataRepository.getApartmentById(room.apartmentId);
                      return ListTile(
                        title: Text(room.name),
                        subtitle: Text(apartment?.name ?? 'Unknown Apartment'),
                        selected: isSelected,
                        selectedTileColor: Colors.blue.shade50,
                        onTap: () {
                          setState(() {
                            selectedEntityType = 'room';
                            selectedEntityId = room.id;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  
                  // Guests branch
                  ExpansionTile(
                    title: const Text('Guests'),
                    leading: const Icon(Icons.person),
                    children: guests.map((guest) {
                      final isSelected = selectedEntityType == 'guest' && 
                                       selectedEntityId == guest.id;
                      return ListTile(
                        title: Text(guest.fullName),
                        subtitle: Text(guest.apartment),
                        selected: isSelected,
                        selectedTileColor: Colors.blue.shade50,
                        onTap: () {
                          setState(() {
                            selectedEntityType = 'guest';
                            selectedEntityId = guest.id;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedEntityId != null
                  ? () {
                      Navigator.of(context).pop({
                        'entityType': selectedEntityType,
                        'entityId': selectedEntityId,
                      });
                    }
                  : null,
              child: const Text('Move'),
            ),
          ],
        ),
      ),
    );

    if (result != null && result['entityId'] != null) {
      await _performMove(
        result['entityType']!,
        result['entityId']!,
      );
    }
  }

  /// Perform move operation
  Future<void> _performMove(String entityType, String entityId) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Determine which entity ID to pass based on type
      String? apartmentId;
      String? roomId;
      String? guestId;

      switch (entityType) {
        case 'apartment':
          apartmentId = entityId;
          break;
        case 'room':
          roomId = entityId;
          break;
        case 'guest':
          guestId = entityId;
          break;
      }

      await widget.controller.moveDocument(
        documentId: widget.document.id,
        newApartmentId: apartmentId,
        newRoomId: roomId,
        newGuestId: guestId,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Document moved successfully'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        widget.onActionComplete?.call();
      }
    } catch (e) {
      if (mounted) {
        // Extract user-friendly error message
        String errorMsg = e.toString();
        if (errorMsg.contains('Exception:')) {
          errorMsg = errorMsg.replaceFirst('Exception:', '').trim();
        }

        setState(() {
          _isLoading = false;
          _errorMessage = errorMsg;
        });

        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Text(
              'Document Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),

            // Loading indicator
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              // Rename button
              OutlinedButton.icon(
                onPressed: _showRenameDialog,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Rename'),
              ),
              const SizedBox(height: 8),

              // Move button
              OutlinedButton.icon(
                onPressed: _showMoveDialog,
                icon: const Icon(Icons.drive_file_move_outlined),
                label: const Text('Move'),
              ),
              const SizedBox(height: 8),

              // Download button
              OutlinedButton.icon(
                onPressed: _performDownload,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Download'),
              ),
              const SizedBox(height: 8),

              // Delete button
              OutlinedButton.icon(
                onPressed: _showDeleteDialog,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ],

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.red.shade900,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
