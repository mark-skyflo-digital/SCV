@IsTest
public with sharing class ScvAccountsV2RestTest {
  private static final String ACC_ID1 = '001RR000011KNed111';
  private static final String ACC_ID2 = '001RR000011Z6rR222';
  private static final String ACC_ID3 = '001RR000011Z6rR333';
  private static final String ACC_ID4 = '001RR000011Z6rR444';
  private static final String ACC_ID5 = '001RR000011Z6rR555';
  private static final Map<String, Decimal> ID_TO_RETRY_ATTEMPT = new Map<String, Decimal>{
    ACC_ID1 => 3.0,
    ACC_ID2 => 0.0,
    ACC_ID3 => 0.0,
    ACC_ID4 => 1.0,
    ACC_ID5 => 0.0
  };
  private static final String ACC_NAME1 = 'Example Account';
  private static final String ACC_NAME2 = 'Test Account 2';
  private static final String ACC_NAME3 = 'Test Account 3';
  private static final String ACC_NAME4 = 'Test Account 4';
  private static final String ACC_NAME5 = 'Test Account 5';
  private static final String ACC_COMP_REG1 = '1234';
  private static final String ACC_COMP_REG2 = '5678';
  private static final String ACC_UID1 = 'UID-1234';
  private static final String ACC_UID2 = 'UID-2345';
  private static final String RAW_REQUEST1 = '{"totalSize": 6,"done": true,"records": [{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"},"Id": "001RR000011KNed111","Name": "Example Account"},{"attributes": {"type": "Account", "url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR222","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR333","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z9sRYAS"},"Id": "001RR000011Z9sR444","Name": "1233"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR555","Name": "Acc12345","Company_Registration_Number__c": "07774205"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR666","Name": "DupeAcc","Company_Registration_Number__c": "07774205"}]}';
  private static final String RAW_REQUEST2 = '{"totalSize":0,"done":true}';
  private static final String RAW_REQUEST3 = '{"totalSize": 5,"done": true,"records": [{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011KNed111","Name": "Test Account 1","SCV_UID_Resolution_Retry__c": true,"SCV_UID_Resolution_Attempts__c":3.0},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR222","Name": "Test Account 2","SCV_UID_Resolution_Retry__c": false,"SCV_UID_Resolution_Attempts__c": 0.0},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR333","Name": "Test Account 3","SCV_UID_Resolution_Retry__c": true},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR444","Name": "Test Account 4","SCV_UID_Resolution_Attempts__c": 1.0},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR555","Name": "Test Account 5"}]}';
  private static final String RAW_REQUEST4 =
    '{"totalSize": 5,"done": true,"records": [{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "' +
    ACC_ID1 +
    '","Name": "' +
    ACC_NAME1 +
    '","SCV_UID_Resolution_Retry__c": true,"SCV_UID_Resolution_Attempts__c": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID1) +
    '}]}';
  private static final String RAW_RECORDS1 = '[{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"},"Id": "001RR000011KNed111","Name": "Example Account"},{"attributes": {"type": "Account", "url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR222","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z6rR333","Name": "Test Account 2"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z9sRYAS"},"Id": "001RR000011Z9sR444","Name": ""},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR555","Name": "Acc12345","Company_Registration_Number__c": "07774205"},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "001RR000011Z9rR666","Name": "DupeAcc","Company_Registration_Number__c": "07774205"}]';
  private static final String RAW_RECORDS2 = '["No records"]';
  private static final String RAW_RECORDS3 =
    '[{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "' +
    ACC_ID1 +
    '","Name": "' +
    ACC_NAME1 +
    '","SCV_UID_Resolution_Retry__c": true,"SCV_UID_Resolution_Attempts__c": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID1) +
    '},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "' +
    ACC_ID2 +
    '","Name": "' +
    ACC_NAME2 +
    '","SCV_UID_Resolution_Retry__c": false,"SCV_UID_Resolution_Attempts__c": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID2) +
    '},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "' +
    ACC_ID3 +
    '","Name": "' +
    ACC_NAME3 +
    '","SCV_UID_Resolution_Retry__c": false},{ "attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "' +
    ACC_ID4 +
    '","Name": "' +
    ACC_NAME4 +
    '","SCV_UID_Resolution_Attempts__c": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID4) +
    '},{"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"Id": "' +
    ACC_ID5 +
    '","Name": "' +
    ACC_NAME5 +
    '"  }]';
  private static final String EXPECTED_SERIALIZED_RESPONSE =
    '[{"Id":"001RR000011KNed111","SCV_UID__c":"UID-1234","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":1.0,"masterCrmId":"001RR000011Z6rR222","recordErrors":[]},{"Id":"001RR000011Z6rR555","SCV_UID__c":"","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":1.0,"masterCrmId":"","recordErrors":[{"errorStatusCode":"NO_CON_EMAIL","errorMessage":"' +
    ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_EMAIL) +
    '","errorFields":["Email"]}]},{"Id":"001RR000011Z6rR333","SCV_UID__c":"UID-2345","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":1.0,"masterCrmId":"001RR000011Z6rR444","recordErrors":[]}]';

  @IsTest
  public static void itShouldParseRequest() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST1
    );

    //WHEN
    ScvCommonRest.RequestDtoSf request = ScvAccountsV2Rest.parseRequestSf(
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
    ScvCommonRest.RequestDtoSf request = ScvAccountsV2Rest.parseRequestSf(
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
    ScvCommonRest.RequestDtoSf request = new ScvCommonRest.RequestDtoSf();
    request.totalSize = 6;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS1);

    //WHEN
    List<ScvAccountsV2Rest.RecordDto> parsedAccDtos = ScvAccountsV2Rest.parseRequestRecords(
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

  @IsTest
  public static void itShouldParseRequestRecordsNoRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoSf request = new ScvCommonRest.RequestDtoSf();
    request.totalSize = 6;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS2);

    //WHEN
    List<ScvAccountsV2Rest.RecordDto> parsedAccDtos = ScvAccountsV2Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(0, parsedAccDtos.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseAccounts() {
    //GIVEN
    List<ScvAccountsV2Rest.RecordDto> recordDtos = new List<ScvAccountsV2Rest.RecordDto>();
    ScvAccountsV2Rest.RecordDto record1 = new ScvAccountsV2Rest.RecordDto();
    record1.Id = ACC_ID1;
    record1.Name = ACC_NAME1;
    record1.Company_Registration_Number_c = ACC_COMP_REG1;
    recordDtos.add(record1);

    ScvAccountsV2Rest.RecordDto record2 = new ScvAccountsV2Rest.RecordDto();
    record2.Id = ACC_ID2;
    record2.Name = ACC_NAME2;
    record2.Company_Registration_Number_c = ACC_COMP_REG2;
    recordDtos.add(record2);

    ScvAccountsV2Rest.RecordDto record3 = new ScvAccountsV2Rest.RecordDto();
    record3.Id = ACC_ID3;
    recordDtos.add(record3);

    //WHEN
    List<Account> accs = ScvAccountsV2Rest.parseRecords(recordDtos);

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
            ScvRecordError.customErrorCodeToMsg.get(
              ScvRecordError.Type.NO_ACC_NAME
            ),
            String.valueOf(ScvRecordError.Type.NO_ACC_NAME),
            new List<String>{ 'Name' }
          )
        }
      )
    );

    //WHEN
    List<ScvCommonRest.ResponseDto> responseDtos = ScvCommonRest.getResult(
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
      ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_ACC_NAME),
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
    ScvCommonRest.ResponseDto responseDto1 = new ScvCommonRest.ResponseDto(
      ACC_ID1,
      ACC_UID1,
      1.0,
      ACC_ID2,
      new List<ScvRecordError>()
    );

    ScvCommonRest.ResponseDto responseDto2 = new ScvCommonRest.ResponseDto(
      ACC_ID5,
      '',
      1.0,
      '',
      new List<ScvRecordError>{
        new ScvRecordError(
          ScvRecordError.customErrorCodeToMsg.get(
            ScvRecordError.Type.NO_CON_EMAIL
          ),
          String.valueOf(ScvRecordError.Type.NO_CON_EMAIL),
          new List<String>{ 'Email' }
        )
      }
    );

    ScvCommonRest.ResponseDto responseDto3 = new ScvCommonRest.ResponseDto(
      ACC_ID3,
      ACC_UID2,
      1.0,
      ACC_ID4,
      new List<ScvRecordError>()
    );

    //WHEN
    String serializedResponse = ScvAccountsV2Rest.serializeResponse(
      new List<ScvCommonRest.ResponseDto>{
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
    //GIVEN
    User testUser = getTestUserWithScvIntegrationPerms();

    //- a request
    RestRequest req = new RestRequest();
    req.requestBody = Blob.valueOf(RAW_REQUEST1);
    req.httpMethod = 'POST';
    req.requestURI = '/services/apexrest/v2/bg/scv-accounts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    Test.startTest();
    String result;
    System.runAs(testUser) {
      ScvAccountsV2Rest.doPost();
      result = res.responseBody.toString();
    }
    Test.stopTest();

    //THEN
    List<ScvCommonRest.ResponseDto> responseDtos = (List<ScvCommonRest.ResponseDto>) JSON.deserialize(
      result,
      List<ScvCommonRest.ResponseDto>.class
    );
    Assert.areEqual(
      6,
      responseDtos.size(),
      'Should be 6 results should be returned'
    );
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

  @IsTest
  public static void itShouldDoPostNoPerms() {
    //GIVEN
    User testUser = getTestUserWithNoPerms();
    Exception expectedException;

    //- a request
    RestRequest req = new RestRequest();
    req.requestBody = Blob.valueOf(RAW_REQUEST1);
    req.httpMethod = 'POST';
    req.requestURI = '/services/apexrest/v2/bg/scv-accounts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    Test.startTest();
    try {
      String result;
      System.runAs(testUser) {
        ScvAccountsV2Rest.doPost();
        result = res.responseBody.toString();
      }
      Test.stopTest();

      //THEN
      List<ScvCommonRest.ResponseDto> responseDtos = (List<ScvCommonRest.ResponseDto>) JSON.deserialize(
        result,
        List<ScvCommonRest.ResponseDto>.class
      );
    } catch (Exception e) {
      expectedException = e;
    }
    Assert.isNotNull(
      expectedException,
      'A running user with no SCV perms should encounter an exception when running the service'
    );
  }

  @IsTest
  public static void itShouldDoPostParseErrorHandlingFields() {
    //GIVEN
    User testUser = getTestUserWithScvIntegrationPerms();
    //- a request
    RestRequest req = new RestRequest();
    req.requestBody = Blob.valueOf(RAW_REQUEST3);
    req.httpMethod = 'POST';
    req.requestURI = '/services/apexrest/v2/bg/scv-accounts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    List<ScvCommonRest.ResponseDto> responseDtos;
    System.runAs(testUser) {
      Test.startTest();
      ScvAccountsV2Rest.doPost();
      String result = res.responseBody.toString();
      Test.stopTest();

      //THEN
      responseDtos = (List<ScvCommonRest.ResponseDto>) JSON.deserialize(
        result,
        List<ScvCommonRest.ResponseDto>.class
      );
    }
    Assert.areEqual(5, responseDtos.size(), '5 results should be returned');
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

  @IsTest
  public static void itShouldDoPostRetryCounter() {
    //GIVEN
    User testUser = getTestUserWithScvIntegrationPerms();
    //- a request
    RestRequest req = new RestRequest();
    req.requestBody = Blob.valueOf(RAW_REQUEST4);
    req.httpMethod = 'POST';
    req.requestURI = '/services/apexrest/v2/bg/scv-accounts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;
    String expected;

    //WHEN - the endpoint is called
    List<ScvCommonRest.ResponseDto> responseDtos;
    String result;
    System.runAs(testUser) {
      Account acc = new Account(Name = ACC_NAME1);
      insert acc;
      acc = [SELECT Id, SCV_UID__c FROM Account WHERE Id = :acc.Id];
      expected =
        '[{"Id":"' +
        ACC_ID1 +
        '","SCV_UID__c":"' +
        acc.SCV_UID__c +
        '","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":' +
        (ID_TO_RETRY_ATTEMPT.get(ACC_ID1) + 1.0) +
        ',"masterCrmId":"' +
        acc.Id +
        '","recordErrors":[]}] ';
      Test.startTest();
      ScvAccountsV2Rest.doPost();
      result = res.responseBody.toString();
      Test.stopTest();

      //THEN
      responseDtos = (List<ScvCommonRest.ResponseDto>) JSON.deserialize(
        result,
        List<ScvCommonRest.ResponseDto>.class
      );
    }
    Assert.areEqual(1, responseDtos.size(), '1 results should be returned');
    Assert.isTrue(
      res.headers.containsKey('Content-Type'),
      'Content-Type header should be present'
    );
    Assert.areEqual(
      'application/json',
      res.headers.get('Content-Type'),
      'Content-Type should be application/json'
    );
    Assert.areEqual(
      expected.normalizeSpace().replace(' ', ''),
      result.normalizeSpace().replace(' ', ''),
      'The actual response should match the expected'
    );
  }

  @IsTest
  public static void itShouldParseRequestRecordsErrorHandlingFields() {
    //GIVEN
    ScvCommonRest.RequestDtoSf request = new ScvCommonRest.RequestDtoSf();
    request.totalSize = 5;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS3);

    //WHEN
    List<ScvAccountsV2Rest.RecordDto> parsedAccDtos = ScvAccountsV2Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(5, parsedAccDtos.size(), '5 records should be parsed');
    ///record 1
    Assert.areEqual(ACC_ID1, parsedAccDtos[0].Id, 'Id should be parsed');
    Assert.areEqual(ACC_NAME1, parsedAccDtos[0].Name, 'Name should be parsed');
    Assert.isTrue(
      parsedAccDtos[0].SCV_UID_Resolution_Retry_c,
      'Retry flag should be true'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID1),
      parsedAccDtos[0].SCV_UID_Resolution_Attempts_c,
      'Resolution attempts should be parsed'
    );
    ///record 2
    Assert.areEqual(ACC_ID2, parsedAccDtos[1].Id, 'Id should be parsed');
    Assert.areEqual(ACC_NAME2, parsedAccDtos[1].Name, 'Name should be parsed');
    Assert.isFalse(
      parsedAccDtos[1].SCV_UID_Resolution_Retry_c,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID2),
      parsedAccDtos[1].SCV_UID_Resolution_Attempts_c,
      'Resolution attempts should be parsed'
    );
    ///record 3
    Assert.areEqual(ACC_ID3, parsedAccDtos[2].Id, 'Id should be parsed');
    Assert.areEqual(ACC_NAME3, parsedAccDtos[2].Name, 'Name should be parsed');
    Assert.isFalse(
      parsedAccDtos[2].SCV_UID_Resolution_Retry_c,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID3),
      parsedAccDtos[2].SCV_UID_Resolution_Attempts_c,
      'Resolution attempts should be parsed'
    );
    ///record 4
    Assert.areEqual(ACC_ID4, parsedAccDtos[3].Id, 'Id should be parsed');
    Assert.areEqual(ACC_NAME4, parsedAccDtos[3].Name, 'Name should be parsed');
    Assert.isFalse(
      parsedAccDtos[3].SCV_UID_Resolution_Retry_c,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID4),
      parsedAccDtos[3].SCV_UID_Resolution_Attempts_c,
      'Resolution attempts should be parsed'
    );
    ///record 5
    Assert.areEqual(ACC_ID5, parsedAccDtos[4].Id, 'Id should be parsed');
    Assert.areEqual(ACC_NAME5, parsedAccDtos[4].Name, 'Name should be parsed');
    Assert.isFalse(
      parsedAccDtos[4].SCV_UID_Resolution_Retry_c,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID5),
      parsedAccDtos[4].SCV_UID_Resolution_Attempts_c,
      'Resolution attempts should be parsed'
    );
  }

  //Utils
  // because ScvTestUtils uses Test.start/stop, these altered methods must be used
  private static User getTestUserWithScvIntegrationPerms() {
    List<Profile> p = [
      SELECT Id
      FROM Profile
      WHERE Name = :ScvTestUtils.INTEGRATION_USER_PROFILE_NAME
      LIMIT 1
    ];
    List<UserRole> r = [
      SELECT Id
      FROM UserRole
      WHERE Name = :ScvTestUtils.INTEGRATION_USER_ROLE_NAME
      LIMIT 1
    ];
    User testUser = new User(
      Username = ScvTestUtils.integrationUserUsername,
      ProfileId = p[0].Id,
      UserRoleId = r[0].Id,
      LastName = 'Test User',
      IsActive = true,
      Email = 'scv.integration@test.com',
      Alias = 'scvint',
      TimeZoneSidKey = 'Europe/London',
      LocaleSidKey = 'en_GB',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US'
    );
    insert testUser;
    List<PermissionSet> ps1 = [
      SELECT Id
      FROM PermissionSet
      WHERE Name = :ScvTestUtils.INTEGRATION_USER_PERM_FIELDS_NAME
      LIMIT 1
    ];
    List<PermissionSet> ps2 = [
      SELECT Id
      FROM PermissionSet
      WHERE Name = :ScvTestUtils.INTEGRATION_USER_PERM_BG_ENDPOINT_NAME
      LIMIT 1
    ];
    ScvTestUtils.assignPsToUser(testUser.Id, ps1[0].Id);
    ScvTestUtils.assignPsToUser(testUser.Id, ps2[0].Id);
    return testUser;
  }

  private static User getTestUserWithNoPerms() {
    List<Profile> p = [
      SELECT Id
      FROM Profile
      WHERE Name = :ScvTestUtils.STANDARD_USER_PROFILE_NAME
      LIMIT 1
    ];
    User testUser = new User(
      Username = ScvTestUtils.standardUserUsername,
      ProfileId = p[0].Id,
      LastName = 'Test User',
      IsActive = true,
      Email = 'scv.standard@test.com',
      Alias = 'scvstd',
      TimeZoneSidKey = 'Europe/London',
      LocaleSidKey = 'en_GB',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US'
    );
    insert testUser;
    return testUser;
  }
}
