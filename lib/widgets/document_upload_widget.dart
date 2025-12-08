import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/document_controller.dart';
import '../models/document.dart';

/// Widget for uploading documents with file selection, validation, and progress tracking
class DocumentUploadWidget extends StatefulWidget {
  const DocumentUploadWidget({
    super.key,
    required this.controller,
    this.apartmentId,
    this.roomId,
    this.guestId,
    this.onUploadComplete,
  });

  final DocumentController controller;
  final String? apartmentId;
  final String? roomId;
  final String? guestId;
  final VoidCallback? onUploadComplete;

  @override
  State<DocumentUploadWidget> createState() => _DocumentUploadWidgetState();
}

class _DocumentUploadWidgetState extends State<DocumentUploadWidget> {
  bool _isUploading = false;
  String? _errorMessage;
  String? _successMessage;
  String? _uploadedFileName;

  /// Pick a file and validate it before uploading
  Future<void> _pickAndUploadFile() async {
    try {
      // Clear previous messages
      setState(() {
        _errorMessage = null;
        _successMessage = null;
      });

      // Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'xlsx', 'xls', 'docx', 'doc'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        // User cancelled
        return;
      }

      final file = result.files.first;

      // Validate file has bytes
      if (file.bytes == null) {
        setState(() {
          _errorMessage = 'Unable to read file. Please try again.';
        });
        return;
      }

      // Validate file name
      if (file.name.trim().isEmpty) {
        setState(() {
          _errorMessage = 'Invalid file name.';
        });
        return;
      }

      // Validate file size (10MB limit)
      if (!Document.validateFileSize(file.size)) {
        setState(() {
          _errorMessage = 'File size exceeds 10MB limit. Please select a smaller file.';
        });
        return;
      }

      // Validate file type
      final extension = file.extension?.toLowerCase() ?? '';
      if (!Document.validateFileType(extension)) {
        setState(() {
          _errorMessage = 'Unsupported file type. Supported formats: PDF, JPG, PNG, Excel, Word.';
        });
        return;
      }

      // All validations passed, upload the file
      setState(() {
        _isUploading = true;
        _errorMessage = null;
        _uploadedFileName = file.name;
      });

      await widget.controller.uploadDocument(
        fileBytes: file.bytes!,
        fileName: file.name,
        fileType: extension,
        apartmentId: widget.apartmentId,
        roomId: widget.roomId,
        guestId: widget.guestId,
      );

      // Upload successful
      if (mounted) {
        setState(() {
          _isUploading = false;
          _successMessage = 'Document "$_uploadedFileName" uploaded successfully!';
        });

        // Clear success message after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _successMessage = null;
              _uploadedFileName = null;
            });
          }
        });

        // Notify parent
        widget.onUploadComplete?.call();
      }
    } catch (e) {
      // Upload failed
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadedFileName = null;
          // Extract user-friendly error message
          String errorMsg = e.toString();
          if (errorMsg.contains('Exception:')) {
            errorMsg = errorMsg.replaceFirst('Exception:', '').trim();
          }
          _errorMessage = errorMsg;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.upload_file_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Upload Document',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Upload button
            FilledButton.icon(
              onPressed: _isUploading ? null : _pickAndUploadFile,
              icon: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_outlined),
              label: Text(_isUploading ? 'Uploading...' : 'Select File'),
            ),

            // Progress indicator
            if (_isUploading) ...[
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: widget.controller,
                builder: (context, _) {
                  final progress = widget.controller.uploadProgress;
                  return Column(
                    children: [
                      LinearProgressIndicator(
                        value: progress > 0 ? progress : null,
                        backgroundColor: Colors.grey.shade200,
                      ),
                      if (progress > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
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
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.red.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Success message
            if (_successMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.green.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _successMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.green.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Supported formats info
            const SizedBox(height: 12),
            Text(
              'Supported formats: PDF, JPG, PNG, Excel, Word (Max 10MB)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
