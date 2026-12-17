// English and Urdu messages from backend development 818a6d8.
const contractErrorMessages = <String, (String, String)>{
  'BAD_REQUEST': (
    'Check your entries and try again.',
    'اپنی درج کردہ معلومات دیکھیں اور دوبارہ کوشش کریں۔',
  ),
  'UNAUTHORIZED': (
    'We could not verify your sign-in. Try again.',
    'ہم آپ کے سائن اِن کی تصدیق نہیں کر سکے۔ دوبارہ کوشش کریں۔',
  ),
  'FORBIDDEN': (
    'You do not have access to this action.',
    'آپ کو اس کارروائی کی اجازت نہیں ہے۔',
  ),
  'NOT_FOUND': ('This item is unavailable.', 'یہ چیز دستیاب نہیں ہے۔'),
  'METHOD_NOT_ALLOWED': (
    'This action is unavailable.',
    'یہ کارروائی دستیاب نہیں ہے۔',
  ),
  'CONFLICT': (
    'We could not complete this request. Review the details and try again.',
    'درخواست مکمل نہیں ہو سکی۔ تفصیلات دیکھ کر دوبارہ کوشش کریں۔',
  ),
  'UNPROCESSABLE_ENTITY': (
    'Check your entries and try again.',
    'اپنی درج کردہ معلومات دیکھیں اور دوبارہ کوشش کریں۔',
  ),
  'TOO_MANY_REQUESTS': (
    'Wait a moment before trying again.',
    'دوبارہ کوشش کرنے سے پہلے کچھ دیر انتظار کریں۔',
  ),
  'INTERNAL_SERVER_ERROR': (
    'Something went wrong. Try again in a moment.',
    'کچھ گڑبڑ ہوئی۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔',
  ),
  'NOT_IMPLEMENTED': (
    'This action is unavailable.',
    'یہ کارروائی دستیاب نہیں ہے۔',
  ),
  'BAD_GATEWAY': (
    'The service is temporarily unavailable. Try again shortly.',
    'سروس عارضی طور پر دستیاب نہیں ہے۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔',
  ),
  'SERVICE_UNAVAILABLE': (
    'The service is temporarily unavailable. Try again shortly.',
    'سروس عارضی طور پر دستیاب نہیں ہے۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔',
  ),
  'DATABASE_ERROR': (
    'We could not complete this request. Try again later.',
    'درخواست مکمل نہیں ہو سکی۔ بعد میں دوبارہ کوشش کریں۔',
  ),
  'PAYLOAD_TOO_LARGE': (
    'Choose a smaller file and try again.',
    'چھوٹی فائل منتخب کریں اور دوبارہ کوشش کریں۔',
  ),
  'PRACTITIONER_NOT_APPROVED': (
    'Your doctor access is unavailable. Check your application status.',
    'ڈاکٹر کی حیثیت سے رسائی دستیاب نہیں ہے۔ اپنی درخواست کی حیثیت دیکھیں۔',
  ),
  'REJECTION_REASON_REQUIRED': (
    'Enter a reason for rejecting this application.',
    'درخواست مسترد کرنے کی وجہ درج کریں۔',
  ),
  'USER_NOT_VERIFIED': (
    'The applicant must verify their account before you can approve it.',
    'منظوری سے پہلے درخواست گزار کو اپنے اکاؤنٹ کی تصدیق کرنی ہوگی۔',
  ),
  'INVALID_STATUS_TRANSITION': (
    'This action is not valid for the current status.',
    'یہ کارروائی موجودہ حیثیت کے لیے درست نہیں ہے۔',
  ),
  'DECISION_ALREADY_RECORDED': (
    'A decision has already been recorded. Refresh to see it.',
    'فیصلہ پہلے ہی درج ہو چکا ہے۔ اسے دیکھنے کے لیے صفحہ تازہ کریں۔',
  ),
  'REGISTRATION_CONFLICT': (
    'We could not complete registration with these details.',
    'ان معلومات کے ساتھ رجسٹریشن مکمل نہیں ہو سکی۔',
  ),
  'DUPLICATE_REGISTRATION_NUMBER': (
    'Check your registration number and try again.',
    'اپنا رجسٹریشن نمبر دیکھیں اور دوبارہ کوشش کریں۔',
  ),
  'ACCOUNT_EXISTS': (
    'We could not complete registration with these details.',
    'ان معلومات کے ساتھ رجسٹریشن مکمل نہیں ہو سکی۔',
  ),
  'PENDING_VERIFICATION': (
    'Verify your contact details to continue.',
    'جاری رکھنے کے لیے اپنی رابطے کی معلومات کی تصدیق کریں۔',
  ),
  'PRACTITIONER_REJECTED': (
    'Your doctor application was rejected. View the decision for details.',
    'آپ کی ڈاکٹر کی درخواست نامنظور ہوئی ہے۔ تفصیلات کے لیے فیصلہ دیکھیں۔',
  ),
  'ORGANIZATION_PENDING': (
    'Your clinic or hospital is awaiting approval.',
    'آپ کے کلینک یا ہسپتال کی منظوری کا انتظار ہے۔',
  ),
  'ACCOUNT_SUSPENDED': (
    'Your account is suspended. Contact support for help.',
    'آپ کا اکاؤنٹ معطل ہے۔ مدد کے لیے معاونت سے رابطہ کریں۔',
  ),
  'ACCOUNT_LOCKED': (
    'Your account is locked. Contact support for help.',
    'آپ کا اکاؤنٹ مقفل ہے۔ مدد کے لیے معاونت سے رابطہ کریں۔',
  ),
  'MFA_REQUIRED': (
    'Complete the security check to continue.',
    'جاری رکھنے کے لیے حفاظتی تصدیق مکمل کریں۔',
  ),
  'MFA_INVALID': (
    'We could not verify this code. Try again.',
    'ہم اس کوڈ کی تصدیق نہیں کر سکے۔ دوبارہ کوشش کریں۔',
  ),
  'INVALID_CREDENTIALS': (
    'Check your sign-in details and try again.',
    'سائن اِن کی معلومات دیکھیں اور دوبارہ کوشش کریں۔',
  ),
  'OTP_INVALID': (
    'Check the verification code and try again.',
    'تصدیقی کوڈ دیکھیں اور دوبارہ کوشش کریں۔',
  ),
  'OTP_EXPIRED': (
    'This code has expired. Request a new code.',
    'اس کوڈ کی مدت ختم ہو گئی ہے۔ نیا کوڈ منگوائیں۔',
  ),
  'RATE_LIMITED': (
    'Wait before trying again.',
    'دوبارہ کوشش کرنے سے پہلے انتظار کریں۔',
  ),
  'WRONG_PORTAL': (
    'Use the portal for your account to sign in.',
    'سائن اِن کے لیے اپنے اکاؤنٹ کا پورٹل استعمال کریں۔',
  ),
  'SLOT_OVERLAP': (
    'This time slot overlaps with an existing availability slot.',
    'یہ وقت آپ کے موجودہ دستیاب وقت سے ٹکرا رہا ہے۔',
  ),
  'SLOT_ALREADY_BOOKED': (
    'This time slot is no longer available. Choose another slot.',
    'یہ وقت اب دستیاب نہیں ہے۔ براہِ کرم کوئی دوسرا وقت منتخب کریں۔',
  ),
  'APPOINTMENT_NOT_CANCELLABLE': (
    'This appointment can no longer be cancelled.',
    'یہ اپائنٹمنٹ اب منسوخ نہیں کی جا سکتی۔',
  ),
  'APPOINTMENT_NOT_COMPLETABLE': (
    'This appointment cannot be completed yet or is no longer active.',
    'یہ اپائنٹمنٹ ابھی مکمل نہیں کی جا سکتی یا اب فعال نہیں ہے۔',
  ),
  'PHONE_ALREADY_REGISTERED': (
    'This phone number is already registered. Sign in or reset your password.',
    'یہ فون نمبر پہلے سے رجسٹرڈ ہے۔ سائن اِن کریں یا اپنا پاس ورڈ دوبارہ ترتیب دیں۔',
  ),
  'EMAIL_ALREADY_REGISTERED': (
    'This email is already registered. Sign in or reset your password.',
    'یہ ای میل پہلے سے رجسٹرڈ ہے۔ سائن اِن کریں یا اپنا پاس ورڈ دوبارہ ترتیب دیں۔',
  ),
  'NATIONAL_ID_ALREADY_REGISTERED': (
    'This CNIC or passport is already registered. Sign in or reset your password.',
    'یہ شناختی کارڈ یا پاسپورٹ پہلے سے رجسٹرڈ ہے۔ سائن اِن کریں یا اپنا پاس ورڈ دوبارہ ترتیب دیں۔',
  ),
  'PROFILE_INCOMPLETE': (
    'Complete your profile before performing this action.',
    'یہ کارروائی کرنے سے پہلے اپنا پروفائل مکمل کریں۔',
  ),
  'CONTACT_ALREADY_VERIFIED': (
    'This contact value is already verified.',
    'رابطے کی اس معلومات کی پہلے ہی تصدیق ہو چکی ہے۔',
  ),
  'PHONE_NUMBER_INVALID': (
    'Enter a valid Pakistani mobile number.',
    'درست پاکستانی موبائل نمبر درج کریں۔',
  ),
  'CONTACT_IDENTIFIER_INVALID': (
    'Enter a valid email address, Pakistani mobile number, or permitted CNIC.',
    'درست ای میل، پاکستانی موبائل نمبر یا مجاز شناختی کارڈ نمبر درج کریں۔',
  ),
  'EMAIL_INVALID': (
    'Enter a valid email address.',
    'درست ای میل ایڈریس درج کریں۔',
  ),
  'NAME_INVALID': (
    'Enter a name using 2 to 100 letters.',
    '2 سے 100 حروف پر مشتمل نام درج کریں۔',
  ),
  'DATE_OF_BIRTH_INVALID': (
    'Enter a valid date of birth.',
    'تاریخِ پیدائش درست درج کریں۔',
  ),
  'CNIC_INVALID': (
    'Enter 13 CNIC digits.',
    'شناختی کارڈ کے 13 ہندسے درج کریں۔',
  ),
  'PASSPORT_NUMBER_INVALID': (
    'Enter 6 to 9 letters or digits.',
    '6 سے 9 حروف یا ہندسے درج کریں۔',
  ),
  'COUNTRY_CODE_INVALID': (
    'Select a valid issuing country.',
    'درست جاری کنندہ ملک منتخب کریں۔',
  ),
  'PMDC_NUMBER_INVALID': (
    'Enter the PMDC number in the expected format, such as 12345-P.',
    'PMDC نمبر مطلوبہ فارمیٹ میں درج کریں، مثلاً 12345-P۔',
  ),
  'FEE_INVALID': (
    'Enter a whole amount from PKR 0 to PKR 50,000.',
    '0 سے 50,000 پاکستانی روپے تک مکمل رقم درج کریں۔',
  ),
  'FEE_CURRENCY_INVALID': (
    'Consultation fees must be denominated in PKR.',
    'مشاورتی فیس پاکستانی روپے میں ہونی چاہیے۔',
  ),
  'VITAL_VALUE_INVALID': (
    'Enter a valid measurement.',
    'درست پیمائش درج کریں۔',
  ),
  'VITAL_VALUE_OUT_OF_RANGE': (
    'Check the measurement and its unit.',
    'پیمائش اور اس کی اکائی دیکھیں۔',
  ),
  'VITAL_UNIT_INVALID': (
    'Select a supported measurement unit.',
    'معاون پیمائشی اکائی منتخب کریں۔',
  ),
  'VITAL_MEASUREMENT_TIME_INVALID': (
    'Enter a valid measurement time.',
    'پیمائش کا درست وقت درج کریں۔',
  ),
  'BLOOD_PRESSURE_INVALID': (
    'Check both blood pressure values.',
    'فشارِ خون کی دونوں قدریں دیکھیں۔',
  ),
  'VITAL_CODE_UNSUPPORTED': (
    'Select a supported vital measurement.',
    'معاون اہم پیمائش منتخب کریں۔',
  ),
  'RECORD_NOT_EDITABLE_BY_PATIENT': (
    'This record cannot be changed by you. Request a correction from its author.',
    'آپ یہ ریکارڈ تبدیل نہیں کر سکتے۔ مصنف سے تصحیح کی درخواست کریں۔',
  ),
  'RECORD_AMENDMENT_REASON_REQUIRED': (
    'Enter a reason for this amendment.',
    'اس ترمیم کی وجہ درج کریں۔',
  ),
  'RECORD_TYPE_INVALID': (
    'Select a supported record type.',
    'معاون ریکارڈ کی قسم منتخب کریں۔',
  ),
  'PRACTITIONER_CAPABILITY_REQUIRED': (
    'Your practitioner category does not allow this action.',
    'آپ کے معالج کے زمرے میں اس کارروائی کی اجازت نہیں ہے۔',
  ),
  'CAPABILITY_CHANGE_REQUIRED': (
    'Select at least one capability to update.',
    'تبدیلی کے لیے کم از کم ایک صلاحیت منتخب کریں۔',
  ),
  'REFERENCE_NOT_FOUND': (
    'This practitioner category is unavailable.',
    'یہ معالج زمرہ دستیاب نہیں ہے۔',
  ),
  'VALIDATION_FAILED': (
    'Check your entries and try again.',
    'اپنی درج کردہ معلومات دیکھیں اور دوبارہ کوشش کریں۔',
  ),
  'IDENTITY_RECONFIRMATION_REQUIRED': (
    'Re-confirm your identity and try again.',
    'اپنی شناخت کی دوبارہ تصدیق کریں اور دوبارہ کوشش کریں۔',
  ),
  'IDENTITY_NOT_FOUND': (
    'No verified identity number is available.',
    'تصدیق شدہ شناختی نمبر دستیاب نہیں ہے۔',
  ),
  'IDENTIFIER_ALREADY_REGISTERED': (
    'This identity number is already registered.',
    'یہ شناختی نمبر پہلے سے رجسٹرڈ ہے۔',
  ),
  'QUALIFICATION_YEAR_INVALID': (
    'Supply the practitioner date of birth and a valid qualification year.',
    'تاریخِ پیدائش اور اہلیت حاصل کرنے کا درست سال درج کریں۔',
  ),
  'FIELD_LOCKED': (
    'Submit a profile change request for this field.',
    'اس خانے کے لیے پروفائل میں تبدیلی کی درخواست دیں۔',
  ),
  'PROFILE_CHANGE_FIELD_INVALID': (
    'Select a supported field for this profile.',
    'اس پروفائل کے لیے دستیاب خانہ منتخب کریں۔',
  ),
  'PROFILE_CHANGE_VALUE_INVALID': (
    'Enter a valid proposed value.',
    'تبدیلی کے لیے درست معلومات درج کریں۔',
  ),
  'PROFILE_CHANGE_DOCUMENT_INVALID': (
    'Choose a supporting document from this profile.',
    'اسی پروفائل کی معاون دستاویز منتخب کریں۔',
  ),
  'PROFILE_CHANGE_NOT_CANCELLABLE': (
    'Only your pending requests can be cancelled.',
    'صرف اپنی زیرِ التوا درخواستیں منسوخ کی جا سکتی ہیں۔',
  ),
  'PROFILE_CHANGE_ALREADY_REVIEWED': (
    'This request has already been processed.',
    'اس درخواست پر کارروائی ہو چکی ہے۔',
  ),
  'PROFILE_CHANGE_REVIEW_NOTE_REQUIRED': (
    'Enter a review note.',
    'جائزے کی وجہ درج کریں۔',
  ),
  'PROFILE_CHANGE_TARGET_INVALID': (
    'This profile is unavailable for the proposed change.',
    'اس پروفائل میں مجوزہ تبدیلی دستیاب نہیں ہے۔',
  ),
  'PRACTITIONER_REFERENCE_UNAVAILABLE': (
    'Select an active practitioner category.',
    'معالج کا فعال زمرہ منتخب کریں۔',
  ),
  'PRACTITIONER_QUALIFICATION_MISMATCH': (
    'Review the qualification and specialization selections.',
    'اہلیت اور تخصص کے منتخب اندراجات کا جائزہ لیں۔',
  ),
  'PMDC_CHECK_REQUIRED': (
    'Record the manual PMDC register check before approval.',
    'منظوری سے پہلے پی ایم ڈی سی رجسٹر کی دستی تصدیق درج کریں۔',
  ),
  'PMDC_CHECK_NOT_APPLICABLE': (
    'Use the checklist for this registration authority.',
    'متعلقہ رجسٹریشن ادارے کی تصدیقی فہرست استعمال کریں۔',
  ),
  'RECORD_CHANGED': (
    'Reload the record before editing it again.',
    'دوبارہ ترمیم سے پہلے ریکارڈ تازہ کریں۔',
  ),
  'RECORD_CORRECTION_AUTHOR_UNAVAILABLE': (
    'A correction cannot be routed to an author for this record.',
    'اس ریکارڈ کی تصحیح کی درخواست مصنف کو نہیں بھیجی جا سکتی۔',
  ),
  'RECORD_CORRECTION_ALREADY_REVIEWED': (
    'This correction request has already been processed.',
    'اس تصحیح کی درخواست پر کارروائی ہو چکی ہے۔',
  ),
  'RECORD_CORRECTION_ACCESS_DENIED': (
    'You cannot review this correction request.',
    'آپ اس تصحیح کی درخواست کا جائزہ نہیں لے سکتے۔',
  ),
  'SESSION_IDLE_TIMEOUT': (
    'Your session ended due to inactivity. Sign in again to continue.',
    'آپ کا سیشن غیر فعالیت کی وجہ سے ختم ہو گیا۔ جاری رکھنے کے لیے دوبارہ سائن اِن کریں۔',
  ),
  'SESSION_EXPIRED': (
    'Your session has ended. Sign in again to continue.',
    'آپ کا سیشن ختم ہو گیا ہے۔ جاری رکھنے کے لیے دوبارہ سائن اِن کریں۔',
  ),
  'FEATURE_DISABLED': (
    'This feature is temporarily disabled. Try again later.',
    'یہ سہولت عارضی طور پر بند ہے۔ کچھ دیر بعد دوبارہ کوشش کریں۔',
  ),
  'API_CLIENT_DISABLED': (
    'Your API client is disabled. Contact support for assistance.',
    'آپ کا اے پی آئی کلائنٹ غیر فعال ہے۔ مدد کے لیے سپورٹ سے رابطہ کریں۔',
  ),
  'SERVICE_TEMPORARILY_DISABLED': (
    'This service is temporarily disabled. Try again later.',
    'یہ سروس عارضی طور پر بند ہے۔ کچھ دیر بعد دوبارہ کوشش کریں۔',
  ),
  'NETWORK_UNAVAILABLE': (
    'Network is unavailable. Check your connection and try again.',
    'نیٹ ورک دستیاب نہیں ہے۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
  ),
  'REQUEST_TIMEOUT': (
    'The request timed out. Try again.',
    'درخواست کا مقررہ وقت ختم ہو گیا۔ دوبارہ کوشش کریں۔',
  ),
  'SERVER_UNREACHABLE': (
    'The server is unreachable. Try again later.',
    'سرور سے رابطہ نہیں ہو سکا۔ کچھ دیر بعد دوبارہ کوشش کریں۔',
  ),
  'PAYMENT_WEBHOOK_INVALID': (
    'The payment notification could not be verified.',
    'ادائیگی کی اطلاع کی تصدیق نہیں ہو سکی۔',
  ),
};
