@IsTest
private class SaIdHolidayControllerTest {
  @IsTest
  static void validateSaId_exposesValidation() {
    IdValidationService.ValidationResult r = SaIdHolidayController.validateSaId(
      '8001015009087'
    );
    System.assertEquals(true, r.isValid);
  }

  @IsTest
  static void searchHolidays_persistsAndReturnsHolidays() {
    Test.setMock(HttpCalloutMock.class, new CalendarificCalloutMock());

    Test.startTest();
    HolidaySearchResult result = SaIdHolidayController.searchHolidays(
      '8001015009087'
    );
    Test.stopTest();

    System.assertEquals(
      true,
      result.success,
      result.message == null ? '' : result.message
    );
    System.assertEquals(2, result.holidays.size());
    System.assertEquals('New Year\'s Day', result.holidays[0].name);
    System.assertEquals(1980, result.birthYear);

    List<Id_Search__c> rows = [
      SELECT Sa_Id_Number__c, Search_Count__c
      FROM Id_Search__c
    ];
    System.assertEquals(1, rows.size());
    System.assertEquals('8001015009087', rows[0].Sa_Id_Number__c);
    System.assertEquals(1, rows[0].Search_Count__c);

    HolidaySearchResult second = SaIdHolidayController.searchHolidays(
      '8001015009087'
    );
    System.assertEquals(true, second.success);
    rows = [
      SELECT Search_Count__c
      FROM Id_Search__c
      WHERE Sa_Id_Number__c = '8001015009087'
    ];
    System.assertEquals(2, rows[0].Search_Count__c);
  }

  @IsTest
  static void getRecentSearchAudit_returnsMaskedRows() {
    insert new Id_Search__c(
      Sa_Id_Number__c = '8001015009087',
      Date_Of_Birth__c = Date.newInstance(1980, 1, 1),
      Gender__c = 'Male',
      Sa_Citizen__c = true,
      Search_Count__c = 1
    );
    List<SearchAuditRow> rows = SaIdHolidayController.getRecentSearchAudit();
    System.assertEquals(1, rows.size());
    System.assert(rows[0].maskedSaId.contains('*****'));
    System.assertEquals('Male', rows[0].genderLabel);
    System.assertEquals(1, rows[0].searchCount);
  }

  @IsTest
  static void searchHolidays_rejectsInvalidId() {
    Test.setMock(HttpCalloutMock.class, new CalendarificCalloutMock());
    HolidaySearchResult result = SaIdHolidayController.searchHolidays('123');
    System.assertEquals(false, result.success);
    System.assertEquals(0, [SELECT COUNT() FROM Id_Search__c]);
  }
}
