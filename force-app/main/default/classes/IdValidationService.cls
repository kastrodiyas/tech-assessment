/**
 * Validates and decodes South African ID numbers per official decoding rules
 * (YYMMDD, gender sequence, citizenship digit, indicator 8/9, Luhn check digit).
 */
public with sharing class IdValidationService {
  public class DecodedId {
    @AuraEnabled
    public String saIdNumber { get; set; }
    @AuraEnabled
    public Date dateOfBirth { get; set; }
    @AuraEnabled
    public String gender { get; set; }
    @AuraEnabled
    public Boolean saCitizen { get; set; }
  }

  public class ValidationResult {
    @AuraEnabled
    public Boolean isValid { get; set; }
    @AuraEnabled
    public String message { get; set; }
    @AuraEnabled
    public DecodedId decoded { get; set; }
  }

  public static ValidationResult validate(String rawInput) {
    ValidationResult result = new ValidationResult();
    result.isValid = false;
    result.decoded = null;

    if (rawInput == null) {
      result.message = 'Please enter your South African ID number.';
      return result;
    }

    String digits = rawInput.replaceAll('[^0-9]', '');
    if (digits.length() != 13) {
      result.message = 'A South African ID number must be exactly 13 digits.';
      return result;
    }

    String yy = digits.substring(0, 2);
    String mm = digits.substring(2, 4);
    String dd = digits.substring(4, 6);
    Integer yyInt = Integer.valueOf(yy);
    Integer mmInt = Integer.valueOf(mm);
    Integer ddInt = Integer.valueOf(dd);

    if (mmInt < 1 || mmInt > 12) {
      result.message = 'The birth month in the ID number is not valid.';
      return result;
    }

    Integer birthYear = yyInt <= 50 ? 2000 + yyInt : 1900 + yyInt;
    if (!isValidCalendarDate(birthYear, mmInt, ddInt)) {
      result.message = 'The birth date encoded in the ID number is not valid.';
      return result;
    }

    Integer genderSeq = Integer.valueOf(digits.substring(6, 10));
    String genderLabel;
    if (genderSeq >= 0 && genderSeq <= 4999) {
      genderLabel = 'Female';
    } else if (genderSeq >= 5000 && genderSeq <= 9999) {
      genderLabel = 'Male';
    } else {
      result.message = 'The gender sequence in the ID number is not valid.';
      return result;
    }

    String citizenDigit = digits.substring(10, 11);
    if (citizenDigit != '0' && citizenDigit != '1') {
      result.message = 'The citizenship digit must be 0 (SA citizen) or 1 (permanent resident).';
      return result;
    }

    String indicator = digits.substring(11, 12);
    if (indicator != '8' && indicator != '9') {
      result.message = 'Digit 12 must be 8 or 9 for a natural person.';
      return result;
    }

    if (!passesLuhn(digits)) {
      result.message = 'The ID number does not pass the checksum (Luhn) validation.';
      return result;
    }

    Date dob = Date.newInstance(birthYear, mmInt, ddInt);

    DecodedId decoded = new DecodedId();
    decoded.saIdNumber = digits;
    decoded.dateOfBirth = dob;
    decoded.gender = genderLabel;
    decoded.saCitizen = citizenDigit == '0';

    result.isValid = true;
    result.message = null;
    result.decoded = decoded;
    return result;
  }

  private static Boolean isValidCalendarDate(
    Integer year,
    Integer month,
    Integer day
  ) {
    if (day < 1 || day > 31) {
      return false;
    }
    try {
      Date d = Date.newInstance(year, month, day);
      return d.month() == month && d.day() == day;
    } catch (Exception e) {
      return false;
    }
  }

  /**
   * Luhn validation on the full 13-digit string (check digit is the last digit).
   */
  @TestVisible
  private static Boolean passesLuhn(String digits13) {
    Integer sum = 0;
    Boolean alternate = false;
    for (Integer i = 12; i >= 0; i--) {
      Integer n = Integer.valueOf(digits13.substring(i, i + 1));
      if (alternate) {
        n *= 2;
        if (n > 9) {
          n -= 9;
        }
      }
      sum += n;
      alternate = !alternate;
    }
    return Math.mod(sum, 10) == 0;
  }
}
