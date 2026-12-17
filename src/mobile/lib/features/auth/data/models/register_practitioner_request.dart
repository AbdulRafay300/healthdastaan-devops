/// Request payload for registering a healthcare practitioner on POST /v1/auth/register/practitioner.
class RegisterPractitionerRequest {
  const RegisterPractitionerRequest({
    required this.password,
    required this.registrationNumber,
    required this.category,
    this.givenName,
    this.familyName,
    this.fullName,
    this.nationalityCode = 'PK',
    this.registrationCountry = 'PK',
    this.registrationAuthority = 'PMDC',
    this.qualification,
    this.categoryReferenceCode,
    this.qualificationCodes = const [],
    this.specializationCodes = const [],
    this.otherQualificationText,
    this.qualificationYear,
    this.dateOfBirth,
    this.bio,
    this.email,
    this.phone,
    this.cnic,
    this.gender,
    this.acceptedTerms = true,
  });

  final String password;
  final String registrationNumber;
  final String category;
  final String? givenName;
  final String? familyName;
  final String? fullName;
  final String nationalityCode;
  final String registrationCountry;
  final String registrationAuthority;
  final String? qualification;
  final String? categoryReferenceCode;
  final List<String> qualificationCodes;
  final List<String> specializationCodes;
  final String? otherQualificationText;
  final int? qualificationYear;
  final String? dateOfBirth;
  final String? bio;
  final String? email;
  final String? phone;
  final String? cnic;
  final String? gender;
  final bool acceptedTerms;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'password': password,
      'registrationNumber': registrationNumber.trim(),
      'category': category.trim(),
      if (categoryReferenceCode != null)
        'categoryReferenceCode': categoryReferenceCode,
      if (qualificationCodes.isNotEmpty)
        'qualificationCodes': qualificationCodes,
      if (specializationCodes.isNotEmpty)
        'specializationCodes': specializationCodes,
      if (otherQualificationText != null)
        'otherQualificationText': otherQualificationText,
      if (qualificationYear != null) 'qualificationYear': qualificationYear,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      'nationality_code': nationalityCode.trim().toUpperCase(),
      'registrationCountry': registrationCountry.trim().toUpperCase(),
      'registrationAuthority': registrationAuthority.trim(),
      'acceptedTerms': acceptedTerms,
    };

    if (givenName != null && givenName!.trim().isNotEmpty) {
      map['givenName'] = givenName!.trim();
    }
    if (familyName != null && familyName!.trim().isNotEmpty) {
      map['familyName'] = familyName!.trim();
    }
    if (fullName != null && fullName!.trim().isNotEmpty) {
      map['fullName'] = fullName!.trim();
    } else if (givenName != null && givenName!.trim().isNotEmpty) {
      final fName = familyName?.trim() ?? '';
      map['fullName'] = fName.isNotEmpty
          ? '${givenName!.trim()} $fName'
          : givenName!.trim();
    }

    if (email != null && email!.trim().isNotEmpty) {
      map['email'] = email!.trim();
    }
    if (phone != null && phone!.trim().isNotEmpty) {
      map['phone'] = phone!.trim();
    }
    if (cnic != null && cnic!.trim().isNotEmpty) {
      map['nationalId'] = cnic!.trim();
    }
    if (gender != null && gender!.trim().isNotEmpty) {
      map['gender'] = gender!.trim();
    }
    if (qualification != null && qualification!.trim().isNotEmpty) {
      map['qualification'] = qualification!.trim();
    }
    if (bio != null && bio!.trim().isNotEmpty) {
      map['bio'] = bio!.trim();
    }

    return map;
  }
}
