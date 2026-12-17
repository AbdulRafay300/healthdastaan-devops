import 'package:flutter/foundation.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';

/// In-memory authenticated document binary retrieved from backend proxy.
@immutable
class DocumentDownloadPayload {
  const DocumentDownloadPayload({
    required this.bytes,
    required this.contentType,
    required this.fileName,
  });

  final Uint8List bytes;
  final String contentType;
  final String fileName;
}

/// Clinical Document Reference model matching /v1/phr/documents.
@immutable
class DocumentReferenceModel {
  const DocumentReferenceModel({
    required this.id,
    required this.docType,
    required this.status,
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
    this.origin = const RecordOrigin(),
    this.description,
    this.checksumSha256,
    this.uploadedAt,
    this.downloadUrl,
  });

  factory DocumentReferenceModel.fromJson(Map<String, dynamic> json) {
    return DocumentReferenceModel(
      origin: RecordOrigin.fromJson(json),
      id: json['id']?.toString() ?? '',
      docType: json['docType']?.toString() ?? 'other',
      status: json['status']?.toString() ?? 'current',
      fileName: json['fileName']?.toString() ?? 'document',
      contentType: json['contentType']?.toString() ?? 'application/pdf',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      description: json['description']?.toString(),
      checksumSha256: json['checksumSha256']?.toString(),
      uploadedAt: json['uploadedAt']?.toString(),
      downloadUrl: (json['downloadUrl'] ?? json['url'])?.toString(),
    );
  }

  final RecordOrigin origin;
  final String id;
  final String docType;
  final String status;
  final String fileName;
  final String contentType;
  final int sizeBytes;
  final String? description;
  final String? checksumSha256;
  final String? uploadedAt;
  final String? downloadUrl;

  bool get isPdf =>
      contentType.contains('pdf') || fileName.toLowerCase().endsWith('.pdf');
  bool get isImage =>
      contentType.contains('image') ||
      fileName.toLowerCase().endsWith('.png') ||
      fileName.toLowerCase().endsWith('.jpg') ||
      fileName.toLowerCase().endsWith('.jpeg');

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get docTypeDisplay {
    switch (docType.toLowerCase()) {
      case 'lab_report':
        return 'Lab Report';
      case 'prescription':
        return 'Prescription';
      case 'imaging_report':
        return 'Imaging / Radiology';
      case 'discharge_summary':
        return 'Discharge Summary';
      case 'referral_letter':
        return 'Referral Letter';
      case 'clinical_note':
        return 'Clinical Note';
      case 'vaccination_card':
        return 'Vaccination Record';
      case 'insurance_card':
        return 'Insurance Card';
      default:
        return 'Clinical Document';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'docType': docType,
    'status': status,
    'fileName': fileName,
    'contentType': contentType,
    'sizeBytes': sizeBytes,
    if (description != null) 'description': description,
    if (checksumSha256 != null) 'checksumSha256': checksumSha256,
    if (uploadedAt != null) 'uploadedAt': uploadedAt,
    if (downloadUrl != null) 'downloadUrl': downloadUrl,
  };
}
