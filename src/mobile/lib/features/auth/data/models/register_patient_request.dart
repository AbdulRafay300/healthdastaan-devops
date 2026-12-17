/// Request payload for registering a new patient on POST /v1/auth/register/patient.
class RegisterPatientRequest {
  const RegisterPatientRequest({
    required this.password,
    this.givenName,
    this.familyName,
    this.fullName,
    this.nationalityCode = 'PK',
    this.email,
    this.phone,
    this.cnic,
    this.dob,
    this.gender,
    this.acceptedTerms = true,
  });

  final String password;
  final String? givenName;
  final String? familyName;
  final String? fullName;
  final String nationalityCode;
  final String? email;
  final String? phone;
  final String? cnic;
  final String? dob;
  final String? gender;
  final bool acceptedTerms;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'password': password,
      'nationality_code': nationalityCode.trim().toUpperCase(),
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
      map['cnic'] = cnic!.trim();
    }
    if (dob != null && dob!.trim().isNotEmpty) {
      map['dateOfBirth'] = dob!.trim();
    }
    if (gender != null && gender!.trim().isNotEmpty) {
      map['gender'] = gender!.trim();
    }
    return map;
  }
}
