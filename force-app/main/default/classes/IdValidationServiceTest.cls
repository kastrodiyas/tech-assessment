@IsTest
private class IdValidationServiceTest {
  @IsTest
  static void validate_acceptsKnownValidId() {
    IdValidationService.ValidationResult r = IdValidationService.validate(
      '8001015009087'
    );
    System.assertEquals(true, r.isValid, 'Expected valid ID');
    System.assertNotEquals(null, r.decoded);
    System.assertEquals('Male', r.decoded.gender);
    System.assertEquals(true, r.decoded.saCitizen);
  }

  @IsTest
  static void validate_rejectsWrongLength() {
    IdValidationService.ValidationResult r = IdValidationService.validate(
      '800101500908'
    );
    System.assertEquals(false, r.isValid);
  }

  @IsTest
  static void validate_rejectsBadLuhn() {
    IdValidationService.ValidationResult r = IdValidationService.validate(
      '8001015009088'
    );
    System.assertEquals(false, r.isValid);
  }

  @IsTest
  static void validate_rejectsBadCitizenshipDigit() {
    IdValidationService.ValidationResult r = IdValidationService.validate(
      '8001015009287'
    );
    System.assertEquals(false, r.isValid);
  }
}
