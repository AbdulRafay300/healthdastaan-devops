/// Provenance supplied by the PHR API. The server authorizes every mutation.
class RecordOrigin {
  const RecordOrigin({
    this.organizationId,
    this.authorId,
    this.createdAt,
    this.updatedAt,
    this.enteredInError = false,
  });

  factory RecordOrigin.fromJson(Map<String, dynamic> json) => RecordOrigin(
    organizationId: json['organizationId']?.toString(),
    authorId: (json['recordedByUserId'] ?? json['uploadedByUserId'])
        ?.toString(),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    enteredInError:
        json['status'] == 'entered_in_error' ||
        json['verificationStatus'] == 'entered_in_error',
  );

  final String? organizationId;
  final String? authorId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool enteredInError;

  static const _personalOrganization = '00000000-0000-4000-8000-000000000001';

  bool ownedBy(String id) =>
      organizationId == _personalOrganization &&
      (authorId == null || authorId == id);

  bool get hasAuthor =>
      authorId != null ||
      (organizationId != null && organizationId != _personalOrganization);

  bool withinDefaultEditWindow(DateTime now) =>
      createdAt != null &&
      !createdAt!.isAfter(now) &&
      now.difference(createdAt!) <= const Duration(hours: 24);

  bool get hasPotentialHistory =>
      createdAt != null && (updatedAt?.isAfter(createdAt!) ?? false);
}
