/**
 * Response payload for the SA ID holiday search action.
 */
public class HolidaySearchResult {
  @AuraEnabled
  public Boolean success { get; set; }
  @AuraEnabled
  public String message { get; set; }
  @AuraEnabled
  public String dobIso { get; set; }
  @AuraEnabled
  public String gender { get; set; }
  @AuraEnabled
  public Boolean saCitizen { get; set; }
  @AuraEnabled
  public Decimal searchCount { get; set; }
  @AuraEnabled
  public Integer birthYear { get; set; }
  @AuraEnabled
  public List<HolidayService.HolidayDto> holidays { get; set; }
}
