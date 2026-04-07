/**
 * Facade for LWC: validates SA IDs, persists searches, and returns Calendarific holidays.
 */
public with sharing class SaIdHolidayController {
  @AuraEnabled(cacheable=true)
  public static IdValidationService.ValidationResult validateSaId(
    String saIdRaw
  ) {
    return IdValidationService.validate(saIdRaw);
  }

  @AuraEnabled
  public static HolidaySearchResult searchHolidays(String saIdRaw) {
    HolidaySearchResult result = new HolidaySearchResult();
    result.holidays = new List<HolidayService.HolidayDto>();
    try {
      IdValidationService.ValidationResult vr = IdValidationService.validate(
        saIdRaw
      );
      if (!vr.isValid || vr.decoded == null) {
        result.success = false;
        result.message = vr.message != null ? vr.message : 'Invalid ID number.';
        return result;
      }

      Integer birthYear = vr.decoded.dateOfBirth.year();
      // Callouts must run before DML in the same transaction (Salesforce governor rule).
      // Holidays are fetched first; the ID search row is persisted only after a successful response.
      List<HolidayService.HolidayDto> holidays = HolidayService.fetchHolidaysForYear(
        birthYear
      );
      IdSearchRepository.UpsertResult saved = IdSearchRepository.saveOrIncrement(
        vr.decoded
      );

      result.success = true;
      result.message = null;
      result.dobIso = formatDate(vr.decoded.dateOfBirth);
      result.gender = vr.decoded.gender;
      result.saCitizen = vr.decoded.saCitizen;
      result.searchCount = saved.searchCount;
      result.birthYear = birthYear;
      result.holidays = holidays;
      return result;
    } catch (AuraHandledException e) {
      result.success = false;
      result.message = e.getMessage();
      return result;
    } catch (Exception e) {
      result.success = false;
      result.message = 'Something went wrong. Please try again.';
      return result;
    }
  }

  /**
   * Recent persisted searches for demo verification (masked SA IDs).
   */
  @AuraEnabled(cacheable=true)
  public static List<SearchAuditRow> getRecentSearchAudit() {
    List<Id_Search__c> rows = [
      SELECT
        Sa_Id_Number__c,
        Search_Count__c,
        Date_Of_Birth__c,
        Gender__c,
        LastModifiedDate
      FROM Id_Search__c
      ORDER BY LastModifiedDate DESC
      LIMIT 15
    ];
    List<SearchAuditRow> out = new List<SearchAuditRow>();
    for (Id_Search__c r : rows) {
      SearchAuditRow a = new SearchAuditRow();
      a.maskedSaId = maskSaId(r.Sa_Id_Number__c);
      a.searchCount = r.Search_Count__c;
      a.dobIso = r.Date_Of_Birth__c != null
        ? formatDate(r.Date_Of_Birth__c)
        : null;
      a.genderLabel = r.Gender__c;
      a.lastModifiedDisplay = r.LastModifiedDate != null
        ? r.LastModifiedDate.formatGmt('yyyy-MM-dd HH:mm') + ' UTC'
        : null;
      out.add(a);
    }
    return out;
  }

  @TestVisible
  private static String maskSaId(String idDigits) {
    if (String.isBlank(idDigits) || idDigits.length() != 13) {
      return '*************';
    }
    return idDigits.substring(0, 4) + '*****' + idDigits.substring(10, 13);
  }

  private static String formatDate(Date d) {
    if (d == null) {
      return null;
    }
    Datetime dt = Datetime.newInstanceGmt(d.year(), d.month(), d.day());
    return dt.formatGmt('yyyy-MM-dd');
  }
}
