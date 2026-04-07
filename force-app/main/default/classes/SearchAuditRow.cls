/**
 * Masked row for demo/verification of persisted Id_Search__c records.
 */
public class SearchAuditRow {
  @AuraEnabled
  public String maskedSaId { get; set; }
  @AuraEnabled
  public Decimal searchCount { get; set; }
  @AuraEnabled
  public String dobIso { get; set; }
  @AuraEnabled
  public String genderLabel { get; set; }
  @AuraEnabled
  public String lastModifiedDisplay { get; set; }
}
