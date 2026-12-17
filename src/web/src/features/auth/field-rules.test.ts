import { describe, expect, it } from "vitest";
import {
  cnicNumber,
  dateOfBirth,
  emailAddress,
  facilityPhone,
  formatCnicInputMask,
  formatPkPhoneInputMask,
  formatPmdcInputMask,
  passportNumber,
  personName,
  pkMobilePhone,
  pkrFeeAmount,
  pmdcNumber,
  validateQualificationYear,
} from "./field-rules";

describe("CR-02 validation rules and input masks", () => {
  it("normalizes and rejects Pakistani mobile and facility phone numbers", () => {
    expect(pkMobilePhone.parse("0300-1234567")).toBe("+923001234567");
    expect(pkMobilePhone.parse("923001234567")).toBe("+923001234567");
    expect(pkMobilePhone.safeParse("+14155550123").success).toBe(false);
    expect(facilityPhone.parse("042-35889000")).toBe("+924235889000");
  });

  it("validates English and Urdu person names without digits", () => {
    expect(personName.parse("  Dr. Ali   Raza  ")).toBe("Dr. Ali Raza");
    expect(personName.parse("ڈاکٹر علی رضا")).toBe("ڈاکٹر علی رضا");
    expect(personName.safeParse("Dr. Ali 2").success).toBe(false);
    expect(personName.safeParse("A").success).toBe(false);
  });

  it("normalizes CNIC, passport, and PMDC registration numbers", () => {
    expect(cnicNumber.parse("12345-1234567-1")).toBe("1234512345671");
    expect(cnicNumber.safeParse("12345-123").success).toBe(false);
    expect(passportNumber.parse(" ab123456 ")).toBe("AB123456");
    expect(passportNumber.safeParse("A1").success).toBe(false);
    expect(pmdcNumber.parse("12345-p")).toBe("12345-P");
    expect(pmdcNumber.safeParse("PMDC-12345").success).toBe(false);
  });

  it("validates dates of birth, integer PKR fees, and qualification year bounds", () => {
    expect(dateOfBirth.safeParse("1990-05-14").success).toBe(true);
    expect(dateOfBirth.safeParse("2099-01-01").success).toBe(false);
    expect(dateOfBirth.safeParse("1880-01-01").success).toBe(false);
    expect(pkrFeeAmount.safeParse(1500).success).toBe(true);
    expect(pkrFeeAmount.safeParse(1500.5).success).toBe(false);
    expect(pkrFeeAmount.safeParse(60000).success).toBe(false);
    expect(validateQualificationYear(2016, "1990-05-14")).toBe(true);
    expect(validateQualificationYear(2000, "1990-05-14")).toBe(false);
    expect(validateQualificationYear(2016, undefined)).toBe(false);
  });

  it("formats display input masks cleanly without modifying valid emails", () => {
    expect(emailAddress.parse(" Dr.Ali@Example.COM ")).toBe("dr.ali@example.com");
    expect(formatCnicInputMask("1234512345671")).toBe("12345-1234567-1");
    expect(formatPkPhoneInputMask("03001234567")).toBe("0300-1234567");
    expect(formatPmdcInputMask("12345-p")).toBe("12345-P");
  });
});
