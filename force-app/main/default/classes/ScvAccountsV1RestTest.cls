@IsTest
public with sharing class ScvAccountsV1RestTest {
  private static final String RAW_REQUEST1 = '{"totalSize": 6,"done": true,"records": [{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"},"Id": "001RR000011KNed111","Name": "Example Account"},{"attributes": {"type": "Account", "url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR222","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR333","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z9sRYAS"},"Id": "001RR000011Z9sR444","Name": ""},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR555","Name": "Acc12345","Company_Registration_Number__c": "07774205"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR666","Name": "DupeAcc","Company_Registration_Number__c": "07774205"}]}';
  private static final String RAW_REQUEST2 = '{"totalSize":0,"done":true}';
  private static final String RAW_RECORDS1 = '[{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"},"Id": "001RR000011KNed111","Name": "Example Account"},{"attributes": {"type": "Account", "url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR222","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR333","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z9sRYAS"},"Id": "001RR000011Z9sR444","Name": ""},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR555","Name": "Acc12345","Company_Registration_Number__c": "07774205"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR666","Name": "DupeAcc","Company_Registration_Number__c": "07774205"}]';
  private static final String RAW_RECORDS2 = '["No records"]';
  private static final String ACC_ID1 = '001RR000011KNed111';
  private static final String ACC_ID2 = '001RR000011Z6rR222';
  private static final String ACC_ID3 = '001RR000011Z6rR333';
  private static final String ACC_ID4 = '001RR000011Z6rR444';
  private static final String ACC_ID5 = '001RR000011Z6rR555';
  private static final String ACC_NAME1 = 'Example Account';
  private static final String ACC_NAME2 = 'Test Account 2';
  private static final String ACC_COMP_REG1 = '1234';
  private static final String ACC_COMP_REG2 = '5678';
  private static final String ACC_UID1 = 'UID-1234';
  private static final String ACC_UID2 = 'UID-2345';
  private static final String EXPECTED_SERIALIZED_RESPONSE = '[ {  "Id" : "001RR000011KNed111",  "SCV_UID__c" : "UID-1234",  "masterCrmId" : "001RR000011Z6rR222",  "recordErrors" : [ ]}, {  "Id" : "001RR000011Z6rR555",  "SCV_UID__c" : "",  "masterCrmId" : "",  "recordErrors" : [ {    "errorStatusCode" : "NO_CON_EMAIL",   "errorMessage" : "No Contact Email supplied",    "errorFields" : [ "Email" ]  } ]}, {  "Id" : "001RR000011Z6rR333",  "SCV_UID__c" : "UID-2345",  "masterCrmId" : "001RR000011Z6rR444",  "recordErrors" : [ ]} ]';

  @IsTest
  public static void itShouldParseRequest() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST1
    );

    //WHEN
    ScvAccountsV1Rest.RequestDto request = ScvAccountsV1Rest.parseRequest(
      wrapper
    );

    //THEN
    Assert.areEqual(6, request.totalSize, 'totalSize should be 6');
    Assert.areEqual(true, request.done, 'done should be true');
    Assert.areEqual(6, request.records.size(), '6 records should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestNoRecords() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST2
    );

    //WHEN
    ScvAccountsV1Rest.RequestDto request = ScvAccountsV1Rest.parseRequest(
      wrapper
    );

    //THEN
    Assert.areEqual(0, request.totalSize, '0 records should be parsed');
    Assert.areEqual(true, request.done, '  done should be true');
    Assert.areEqual(0, request.records.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestRecords() {
    //GIVEN
    ScvAccountsV1Rest.RequestDto request = new ScvAccountsV1Rest.RequestDto();
    request.totalSize = 6;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS1);

    //WHEN
    List<ScvAccountsV1Rest.ScvAccountRecordDto> parsedAccDtos = ScvAccountsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(6, parsedAccDtos.size(), '6 records should be parsed');
    Assert.areEqual(
      'Example Account',
      parsedAccDtos[0].Name,
      'Name should be parsed'
    );
    Assert.areEqual(
      '001RR000011KNed111',
      parsedAccDtos[0].Id,
      'Id should be parsed'
    );
    Assert.areEqual(
      'Test Account 2',
      parsedAccDtos[1].Name,
      'Name should be parsed'
    );
    Assert.areEqual(
      '001RR000011Z6rR222',
      parsedAccDtos[1].Id,
      'Id should be parsed'
    );
    Assert.areEqual(
      '001RR000011Z9rR555',
      parsedAccDtos[4].Id,
      'Id should be parsed'
    );
    Assert.areEqual('Acc12345', parsedAccDtos[4].Name, 'Name should be parsed');
    Assert.areEqual(
      '07774205',
      parsedAccDtos[4].Company_Registration_Number_c,
      'Company_Registration_Number__c should be parsed'
    );
    Assert.areEqual(
      '001RR000011Z9rR666',
      parsedAccDtos[5].Id,
      'Id should be parsed'
    );
    Assert.areEqual('DupeAcc', parsedAccDtos[5].Name, 'Name should be parsed');
    Assert.areEqual(
      '07774205',
      parsedAccDtos[4].Company_Registration_Number_c,
      'Company_Registration_Number__c should be parsed'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //False-positive
  @IsTest
  public static void itShouldParseRequestRecords_noRecords() {
    //GIVEN
    ScvAccountsV1Rest.RequestDto request = new ScvAccountsV1Rest.RequestDto();
    request.totalSize = 6;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS2);

    //WHEN
    List<ScvAccountsV1Rest.ScvAccountRecordDto> parsedAccDtos = ScvAccountsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(0, parsedAccDtos.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseAccounts() {
    //GIVEN
    List<ScvAccountsV1Rest.ScvAccountRecordDto> recordDtos = new List<ScvAccountsV1Rest.ScvAccountRecordDto>();
    ScvAccountsV1Rest.ScvAccountRecordDto record1 = new ScvAccountsV1Rest.ScvAccountRecordDto();
    record1.Id = ACC_ID1;
    record1.Name = ACC_NAME1;
    record1.Company_Registration_Number_c = ACC_COMP_REG1;
    recordDtos.add(record1);

    ScvAccountsV1Rest.ScvAccountRecordDto record2 = new ScvAccountsV1Rest.ScvAccountRecordDto();
    record2.Id = ACC_ID2;
    record2.Name = ACC_NAME2;
    record2.Company_Registration_Number_c = ACC_COMP_REG2;
    recordDtos.add(record2);

    ScvAccountsV1Rest.ScvAccountRecordDto record3 = new ScvAccountsV1Rest.ScvAccountRecordDto();
    record3.Id = ACC_ID3;
    recordDtos.add(record3);

    //WHEN
    List<Account> accs = ScvAccountsV1Rest.parseAccounts(recordDtos);

    //THEN
    Assert.areEqual(3, accs.size(), '3 records should be parsed and mapped');
    Assert.areEqual(ACC_ID1, accs[0].Id, 'Id should be parsed and mapped');
    Assert.areEqual(
      ACC_NAME1,
      accs[0].Name,
      'Name should be parsed and mapped'
    );
    Assert.areEqual(
      ACC_COMP_REG1,
      accs[0].AccountNumber,
      'Company_Registration_Number_c should be parsed and mapped'
    );
    Assert.areEqual(ACC_ID2, accs[1].Id, 'Id should be parsed and mapped');
    Assert.areEqual(
      ACC_NAME2,
      accs[1].Name,
      'Name should be parsed and mapped'
    );
    Assert.areEqual(
      ACC_COMP_REG2,
      accs[1].AccountNumber,
      'Company_Registration_Number_c should be parsed and mapped'
    );
    Assert.areEqual(ACC_ID3, accs[2].Id, 'Id should be parsed and mapped');

    Assert.isNull(accs[2].Name, 'Name should be null');
    Assert.isNull(
      accs[2].AccountNumber,
      'Company_Registration_Number_c should be null'
    );
  }

  @IsTest
  public static void itShouldGetResult() {
    //GIVEN
    List<ScvResolutionResult> canonicalResults = new List<ScvResolutionResult>();
    canonicalResults.add(
      new ScvResolutionResult(
        ACC_ID1,
        ACC_UID1,
        ACC_ID2,
        new List<ScvRecordError>()
      )
    );
    canonicalResults.add(
      new ScvResolutionResult(
        ACC_ID3,
        ACC_UID2,
        ACC_ID4,
        new List<ScvRecordError>()
      )
    );
    canonicalResults.add(
      new ScvResolutionResult(
        ACC_ID5,
        '',
        '',
        new List<ScvRecordError>{
          new ScvRecordError(
            ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(
              ScvRecordError.Type.NO_ACC_NAME
            ),
            String.valueOf(ScvRecordError.Type.NO_ACC_NAME),
            new List<String>{ 'Name' }
          )
        }
      )
    );

    //WHEN
    List<ScvAccountsV1Rest.ResponseDto> responseDtos = ScvAccountsV1Rest.getResult(
      canonicalResults
    );

    //THEN
    Assert.areEqual(3, responseDtos.size(), '3 results should be returned');
    //Record 1
    Assert.areEqual(
      ACC_ID1,
      responseDtos[0].id,
      'Id should be parsed and mapped'
    );
    Assert.areEqual(
      ACC_UID1,
      responseDtos[0].uid,
      'Uid should be parsed and mapped'
    );
    Assert.areEqual(
      ACC_ID2,
      responseDtos[0].masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );

    //Record 2
    Assert.areEqual(
      ACC_ID3,
      responseDtos[1].id,
      'Id should be parsed and mapped'
    );
    Assert.areEqual(
      ACC_UID2,
      responseDtos[1].uid,
      'Uid should be parsed and mapped'
    );
    Assert.areEqual(
      ACC_ID4,
      responseDtos[1].masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );
    //Record 3
    Assert.areEqual(
      ACC_ID5,
      responseDtos[2].id,
      'Id should be parsed and mapped'
    );
    Assert.areEqual('', responseDtos[2].uid, 'Uid should be parsed and mapped');
    Assert.areEqual(
      '',
      responseDtos[2].masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );
    Assert.areEqual(
      1,
      responseDtos[2].recordErrors.size(),
      '1 error should be returned'
    );
    //TODO - assert on error
    Assert.areEqual(
      String.valueOf(ScvRecordError.Type.NO_ACC_NAME),
      responseDtos[2].recordErrors[0].errorStatusCode,
      'Error status code should be NO_ACC_NAME'
    );
    Assert.areEqual(
      ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(
        ScvRecordError.Type.NO_ACC_NAME
      ),
      responseDtos[2].recordErrors[0].errorMessage,
      'Error message should match expected'
    );
    Assert.areEqual(
      1,
      responseDtos[2].recordErrors[0].errorFields.size(),
      'Error fields should have 1 entry'
    );
    Assert.areEqual(
      'Name',
      responseDtos[2].recordErrors[0].errorFields[0],
      'Error field should be Name'
    );
  }

  @IsTest
  public static void itShouldSerializeResponse() {
    //GIVEN a list of ResponseDtos
    ScvAccountsV1Rest.ResponseDto responseDto1 = new ScvAccountsV1Rest.ResponseDto(
      ACC_ID1,
      ACC_UID1,
      ACC_ID2,
      new List<ScvRecordError>()
    );

    ScvAccountsV1Rest.ResponseDto responseDto2 = new ScvAccountsV1Rest.ResponseDto(
      ACC_ID5,
      '',
      '',
      new List<ScvRecordError>{
        new ScvRecordError(
          ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(
            ScvRecordError.Type.NO_CON_EMAIL
          ),
          String.valueOf(ScvRecordError.Type.NO_CON_EMAIL),
          new List<String>{ 'Email' }
        )
      }
    );

    ScvAccountsV1Rest.ResponseDto responseDto3 = new ScvAccountsV1Rest.ResponseDto(
      ACC_ID3,
      ACC_UID2,
      ACC_ID4,
      new List<ScvRecordError>()
    );

    //WHEN
    String serializedResponse = ScvAccountsV1Rest.serializeResponse(
      new List<ScvAccountsV1Rest.ResponseDto>{
        responseDto1,
        responseDto2,
        responseDto3
      }
    );

    //THEN
    Assert.areEqual(
      EXPECTED_SERIALIZED_RESPONSE.normalizeSpace().replace(' ', ''),
      serializedResponse.normalizeSpace().replace(' ', ''),
      'Serialized response should match expected'
    );
  }

  @IsTest
  public static void itShouldDoPost() {
    //GIVEN - a request
    RestRequest req = new RestRequest();
    req.requestBody = Blob.valueOf(RAW_REQUEST1);
    req.httpMethod = 'POST';
    req.requestURI = '/services/apexrest/v1/bg/scv-accounts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    Test.startTest();
    ScvAccountsV1Rest.doPost();
    String result = res.responseBody.toString();
    Test.stopTest();

    //THEN
    List<ScvAccountsV1Rest.ResponseDto> responseDtos = (List<ScvAccountsV1Rest.ResponseDto>) JSON.deserialize(
      result,
      List<ScvAccountsV1Rest.ResponseDto>.class
    );
    Assert.areEqual(6, responseDtos.size(), '6 results should be returned');
    Assert.isTrue(
      res.headers.containsKey('Content-Type'),
      'Content-Type header should be present'
    );
    Assert.areEqual(
      'application/json',
      res.headers.get('Content-Type'),
      'Content-Type should be application/json'
    );
  }
}
