@IsTest
public class CalendarificCalloutMock implements HttpCalloutMock {
  public HttpResponse respond(HttpRequest req) {
    HttpResponse res = new HttpResponse();
    res.setStatusCode(200);
    res.setHeader('Content-Type', 'application/json');
    res.setBody(
      '{"meta":{"code":200},"response":{"holidays":[' +
        '{"name":"New Year\'s Day","date":{"iso":"1980-01-01"},"primary_type":"Public holiday"},' +
        '{"name":"Human Rights Day","date":{"iso":"1980-03-21"},"type":["National holiday"]}' +
        ']}}'
    );
    return res;
  }
}
