/**
 * Retrieves South African public/banking holidays from Calendarific for a given year.
 */
public with sharing class HolidayService {
  public class HolidayDto {
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String isoDate { get; set; }
    @AuraEnabled
    public String holidayType { get; set; }
  }

  public static List<HolidayDto> fetchHolidaysForYear(Integer year) {
    if (year == null) {
      throw new AuraHandledException('Year is required.');
    }
    String key = getApiKey();
    if (String.isBlank(key)) {
      throw new AuraHandledException(
        'Calendarific API key is not configured. In Setup, open Custom Metadata Types → Holiday API Config → Manage Records → Default and set API Key.'
      );
    }
    String path =
      '/api/v2/holidays?api_key=' +
      EncodingUtil.urlEncode(key, 'UTF-8') +
      '&country=ZA&year=' +
      year;
    HttpRequest req = new HttpRequest();
    req.setEndpoint('callout:Calendarific_API' + path);
    req.setMethod('GET');
    req.setTimeout(120000);
    Http http = new Http();
    HttpResponse res = http.send(req);
    if (res.getStatusCode() != 200) {
      String body = res.getBody();
      String detail = body != null &&
        body.length() > 500
        ? body.substring(0, 500) + '…'
        : body;
      throw new AuraHandledException(
        'Holiday service returned ' + res.getStatusCode() + '. ' + detail
      );
    }
    return parseHolidays(res.getBody());
  }

  @TestVisible
  private static String getApiKey() {
    if (Test.isRunningTest()) {
      return 'test-api-key';
    }
    Holiday_API_Config__mdt cfg = Holiday_API_Config__mdt.getInstance(
      'Default'
    );
    if (cfg != null && String.isNotBlank(cfg.API_Key__c)) {
      return cfg.API_Key__c;
    }
    return null;
  }

  private static List<HolidayDto> parseHolidays(String jsonBody) {
    List<HolidayDto> out = new List<HolidayDto>();
    if (String.isBlank(jsonBody)) {
      return out;
    }
    Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(
      jsonBody
    );
    if (root == null) {
      return out;
    }
    Map<String, Object> response = (Map<String, Object>) root.get('response');
    if (response == null) {
      return out;
    }
    List<Object> holidays = (List<Object>) response.get('holidays');
    if (holidays == null) {
      return out;
    }
    for (Object hObj : holidays) {
      Map<String, Object> h = (Map<String, Object>) hObj;
      if (h == null) {
        continue;
      }
      HolidayDto dto = new HolidayDto();
      dto.name = (String) h.get('name');
      Object dateObj = h.get('date');
      if (dateObj instanceof Map<String, Object>) {
        Map<String, Object> dateMap = (Map<String, Object>) dateObj;
        dto.isoDate = (String) dateMap.get('iso');
      }
      dto.holidayType = (String) h.get('primary_type');
      if (String.isBlank(dto.holidayType)) {
        List<Object> types = (List<Object>) h.get('type');
        if (types != null && !types.isEmpty()) {
          dto.holidayType = String.valueOf(types[0]);
        }
      }
      out.add(dto);
    }
    return out;
  }
}
