/**
 * Persists valid SA ID searches and increments the per-ID counter.
 */
public with sharing class IdSearchRepository {
  public class UpsertResult {
    @AuraEnabled
    public Id recordId { get; set; }
    @AuraEnabled
    public Decimal searchCount { get; set; }
  }

  public static UpsertResult saveOrIncrement(
    IdValidationService.DecodedId decoded
  ) {
    if (decoded == null || String.isBlank(decoded.saIdNumber)) {
      throw new AuraHandledException('Cannot save an empty ID number.');
    }

    String idNum = decoded.saIdNumber;
    UpsertResult out = new UpsertResult();

    List<Id_Search__c> existing = [
      SELECT Id, Search_Count__c
      FROM Id_Search__c
      WHERE Sa_Id_Number__c = :idNum
      FOR UPDATE
    ];

    if (existing.isEmpty()) {
      Id_Search__c rec = new Id_Search__c(
        Sa_Id_Number__c = idNum,
        Date_Of_Birth__c = decoded.dateOfBirth,
        Gender__c = decoded.gender,
        Sa_Citizen__c = decoded.saCitizen,
        Search_Count__c = 1
      );
      insert rec;
      out.recordId = rec.Id;
      out.searchCount = 1;
    } else {
      Id_Search__c rec = existing[0];
      Decimal current = rec.Search_Count__c == null ? 0 : rec.Search_Count__c;
      rec.Search_Count__c = current + 1;
      rec.Date_Of_Birth__c = decoded.dateOfBirth;
      rec.Gender__c = decoded.gender;
      rec.Sa_Citizen__c = decoded.saCitizen;
      update rec;
      out.recordId = rec.Id;
      out.searchCount = rec.Search_Count__c;
    }

    return out;
  }
}
