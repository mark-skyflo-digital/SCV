@IsTest
public with sharing class ScvContactsV2RestTest {
  private static final String RAW_REQUEST1 = '{"totalSize": 2,"done": true,"records": [{"attributes": {"type": "Contact","url": "/services/data/v60.0/sobjects/Contact/003RR000010fBlhYAE"},"Id": "003RR000010fBlhYAE","LastName": "Test Contact","FirstName": "Test","Email1__c": "test1@test.com","Salutation": "Rev","Account": {"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"},"SCV_UID__c": "IUKO-000014"},"SCV_UID_Resolution_Attempts__c": 0.0,"SCV_UID_Resolution_Retry__c": false},{"attributes": {"type": "Contact","url": "/services/data/v60.0/sobjects/Contact/003RR000010poSqYAI"},"Id": "003RR000010poSqYAI","LastName": "Test Contact 2","FirstName": null,"Email1__c": "test.account2@test.com","Salutation": null,"Account": {"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"SCV_UID__c": "123456"},"SCV_UID_Resolution_Attempts__c": 1.0,"SCV_UID_Resolution_Retry__c": true}]}';
  private static final String RAW_REQUEST2 = '{"totalSize":0,"done":true}';
  private static final String RAW_RECORDS1 = '[{"attributes": {"type": "Contact","url": "/services/data/v60.0/sobjects/Contact/003RR000010fBlhYAE"},"Id": "003RR000010fBlhYAE","LastName": "Test Contact","FirstName": "Test","Email1__c": "test1@test.com","Salutation": "Rev","Account": {"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"},"SCV_UID__c": "IUKO-000014"},"SCV_UID_Resolution_Attempts__c": null,"SCV_UID_Resolution_Retry__c": false},{"attributes": {"type": "Contact","url": "/services/data/v60.0/sobjects/Contact/003RR000010poSqYAI"},"Id": "003RR000010poSqYAI","LastName": "Test Contact 2","FirstName": null,"Email1__c": "test.account2@test.com","Salutation": null,"Account": {"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"SCV_UID__c": "123456"},"SCV_UID_Resolution_Attempts__c": 1.0,"SCV_UID_Resolution_Retry__c": true}, {"attributes": {"type": "Contact","url": "/services/data/v60.0/sobjects/Contact/003RR000010poSqYAI"},"Id": "003RR000090poSqYAI","LastName": "Test Contact 42","FirstName": null,"Email1__c": "test.account42@test.com","Salutation": null,"Account": {"attributes": {"type": "Account","url": "/services/data/v60.0/sobjects/Account/001RR000011Z6rRYAS"},"SCV_UID__c": "123456"}}]';
  private static final String RAW_RECORDS2 = '["No records"]';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID1 = '003Pt00000VyA0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID2 = '003Pt00000VyB0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID3 = '003Pt00000VyC0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID4 = '003Pt00000VyD0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID5 = '003Pt00000VyE0HIAV';
  private static final String CONTACT_NAME1 = 'Test Contact 1';
  private static final String CONTACT_NAME2 = 'Test Contact 2';
  private static final String CONTACT_NAME3 = 'Test Contact 3';
  private static final String CONTACT_NAME4 = 'Test Contact 4';
  private static final String CONTACT_NAME5 = 'Test Contact 5';
  private static final String CONTACT_NAME6 = 'Test Contact 6';
  private static final String CONTACT_EMAIL1 = 'test1@test.com';
  private static final String CONTACT_EMAIL2 = 'test2@test.com';
  private static final String CONTACT_EMAIL3 = 'test3@test.com';
  private static final String CONTACT_EMAIL4 = 'test4@test.com';
  private static final String CONTACT_EMAIL5 = 'test5@test.com';
  private static final String CONTACT_EMAIL6 = 'test6@test.com';
  private static final String CONTACT_FIRSTNAME1 = 'Test1';
  private static final String CONTACT_FIRSTNAME2 = 'Test2';
  private static final String CONTACT_SAL1 = 'Mr';
  private static final String CONTACT_SAL2 = 'Rev';
  private static final String CONTACT_UID1 = 'IUKP-000075';
  private static final String CONTACT_UID2 = 'IUKP-000010';
  private static final String EXPECTED_SERIALIZED_RESPONSE =
    '[ {  "Id" : "' +
    CONTACT_ID1 +
    '",  "SCV_UID__c" : "' +
    CONTACT_UID1 +
    '","SCV_UID_Resolution_Retry__c": false, "SCV_UID_Resolution_Attempts__c": 0.0,  "masterCrmId" : "' +
    CONTACT_ID2 +
    '",  "recordErrors" : [ ]}, {  "Id" : "' +
    CONTACT_ID3 +
    '",  "SCV_UID__c" : "","SCV_UID_Resolution_Retry__c": false, "SCV_UID_Resolution_Attempts__c": 0.0,  "masterCrmId" : "",  "recordErrors" : [ {    "errorStatusCode" : "NO_CON_EMAIL",   "errorMessage" : "' +
    ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_EMAIL) +
    '",    "errorFields" : [ "Email" ]  } ]}, {  "Id" : "' +
    CONTACT_ID4 +
    '",  "SCV_UID__c" : "' +
    CONTACT_UID2 +
    '","SCV_UID_Resolution_Retry__c": false, "SCV_UID_Resolution_Attempts__c": 0.0,  "masterCrmId" : "' +
    CONTACT_ID5 +
    '",  "recordErrors" : [ ]} ]';

  @IsTest
  public static void itShouldParseRequest() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST1
    );

    //WHEN
    ScvCommonRest.RequestDtoSf request = ScvContactsV2Rest.parseRequestSf(
      wrapper
    );

    //THEN
    Assert.areEqual(2, request.totalSize, 'totalSize should be 2');
    Assert.areEqual(true, request.done, 'done should be true');
    Assert.areEqual(2, request.records.size(), '2 records should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestNoRecords() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST2
    );

    //WHEN
    ScvCommonRest.RequestDtoSf request = ScvContactsV2Rest.parseRequestSf(
      wrapper
    );

    //THEN
    Assert.areEqual(0, request.totalSize, '0 records should be parsed');
    Assert.areEqual(true, request.done, 'done should be true');
    Assert.areEqual(0, request.records.size(), '0 records should be parsed');
  }

  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  @IsTest
  public static void itShouldParseRequestRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoSf request = new ScvCommonRest.RequestDtoSf();
    request.totalSize = 2;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS1);

    //WHEN
    List<ScvContactsV2Rest.RecordDto> parsedRecDtos = ScvContactsV2Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(3, parsedRecDtos.size(), '3 records should be parsed');
    //Rec 1
    Assert.areEqual(
      'Test Contact',
      parsedRecDtos[0].LastName,
      'LastName should be parsed'
    );

    Assert.areEqual(
      '003RR000010fBlhYAE',
      parsedRecDtos[0].Id,
      'Id should be parsed'
    );

    Assert.areEqual(
      'Test',
      parsedRecDtos[0].FirstName,
      'FirstName should be parsed'
    );

    Assert.areEqual(
      'test1@test.com',
      parsedRecDtos[0].Email1_c,
      'Email1_c should be parsed'
    );

    Assert.areEqual(
      'Rev',
      parsedRecDtos[0].Salutation,
      'Salutation should be parsed'
    );
    Assert.isTrue(
      ScvContactsV2Rest.sourceRecordIdToParentUid.containsKey(
        '003RR000010fBlhYAE'
      ),
      'sourceRecordIdToParentUid should contain the key'
    );
    Assert.areEqual(
      'IUKO-000014',
      ScvContactsV2Rest.sourceRecordIdToParentUid.get('003RR000010fBlhYAE'),
      'sourceRecordIdToParentUid should contain the value'
    );
    Assert.areEqual(
      false,
      parsedRecDtos[0].SCV_UID_Resolution_Retry_c,
      'SCV_UID_Resolution_Retry_c should be parsed'
    );
    Assert.areEqual(
      0,
      parsedRecDtos[0].SCV_UID_Resolution_Attempts_c,
      'SCV_UID_Resolution_Attempts_c should be parsed'
    );

    //Rec 2
    Assert.areEqual(
      'Test Contact 2',
      parsedRecDtos[1].LastName,
      'LastName should be parsed'
    );
    Assert.areEqual(
      '003RR000010poSqYAI',
      parsedRecDtos[1].Id,
      'Id should be parsed'
    );

    Assert.isNull(
      parsedRecDtos[1].FirstName,
      'FirstName should be parsed as null'
    );

    Assert.areEqual(
      'test.account2@test.com',
      parsedRecDtos[1].Email1_c,
      'Email1_c should be parsed'
    );

    Assert.isNull(
      parsedRecDtos[1].Salutation,
      'Salutation should be parsed as null'
    );
    Assert.isTrue(
      ScvContactsV2Rest.sourceRecordIdToParentUid.containsKey(
        '003RR000010poSqYAI'
      ),
      'sourceRecordIdToParentUid should contain the key'
    );
    Assert.areEqual(
      '123456',
      ScvContactsV2Rest.sourceRecordIdToParentUid.get('003RR000010poSqYAI'),
      'sourceRecordIdToParentUid should contain the value'
    );
    Assert.areEqual(
      true,
      parsedRecDtos[1].SCV_UID_Resolution_Retry_c,
      'SCV_UID_Resolution_Retry_c should be parsed'
    );
    Assert.areEqual(
      1,
      parsedRecDtos[1].SCV_UID_Resolution_Attempts_c,
      'SCV_UID_Resolution_Attempts_c should be parsed'
    );

    //Rec 3
    Assert.areEqual(
      'Test Contact 42',
      parsedRecDtos[2].LastName,
      'LastName should be parsed'
    );
    Assert.areEqual(
      '003RR000090poSqYAI',
      parsedRecDtos[2].Id,
      'Id should be parsed'
    );

    Assert.isNull(
      parsedRecDtos[2].FirstName,
      'FirstName should be parsed as null'
    );

    Assert.areEqual(
      'test.account42@test.com',
      parsedRecDtos[2].Email1_c,
      'Email1_c should be parsed'
    );

    Assert.isNull(
      parsedRecDtos[2].Salutation,
      'Salutation should be parsed as null'
    );
    Assert.isTrue(
      ScvContactsV2Rest.sourceRecordIdToParentUid.containsKey(
        '003RR000090poSqYAI'
      ),
      'sourceRecordIdToParentUid should contain the key'
    );
    Assert.areEqual(
      '123456',
      ScvContactsV2Rest.sourceRecordIdToParentUid.get('003RR000010poSqYAI'),
      'sourceRecordIdToParentUid should contain the value'
    );
    Assert.areEqual(
      false,
      parsedRecDtos[2].SCV_UID_Resolution_Retry_c,
      'SCV_UID_Resolution_Retry_c should be parsed'
    );
    Assert.areEqual(
      0,
      parsedRecDtos[2].SCV_UID_Resolution_Attempts_c,
      'SCV_UID_Resolution_Attempts_c should be parsed'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //False-positive
  @IsTest
  public static void itShouldParseRequestRecords_noRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoSf request = new ScvCommonRest.RequestDtoSf();
    request.totalSize = 6;
    request.done = true;
    request.records = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS2);

    //WHEN
    List<ScvContactsV2Rest.RecordDto> parsedRecDtos = ScvContactsV2Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(0, parsedRecDtos.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseContacts() {
    //GIVEN
    List<ScvContactsV2Rest.RecordDto> recordDtos = new List<ScvContactsV2Rest.RecordDto>();
    ScvContactsV2Rest.RecordDto record1 = new ScvContactsV2Rest.RecordDto();
    record1.Id = CONTACT_ID1;
    record1.LastName = CONTACT_NAME1;
    record1.Email1_c = CONTACT_EMAIL1;
    record1.FirstName = CONTACT_FIRSTNAME1;
    record1.Salutation = CONTACT_SAL1;
    record1.SCV_UID_Resolution_Attempts_c = 1;
    record1.SCV_UID_Resolution_Retry_c = true;
    recordDtos.add(record1);

    ScvContactsV2Rest.RecordDto record2 = new ScvContactsV2Rest.RecordDto();
    record2.Id = CONTACT_ID2;
    record2.LastName = CONTACT_NAME2;
    record2.Email1_c = CONTACT_EMAIL2;
    record2.FirstName = CONTACT_FIRSTNAME2;
    record2.Salutation = CONTACT_SAL2;
    record2.SCV_UID_Resolution_Attempts_c = 1;
    record2.SCV_UID_Resolution_Retry_c = true;
    recordDtos.add(record2);

    ScvContactsV2Rest.RecordDto record3 = new ScvContactsV2Rest.RecordDto();
    record3.Id = CONTACT_ID3;
    record3.SCV_UID_Resolution_Attempts_c = 0;
    record3.SCV_UID_Resolution_Retry_c = false;
    recordDtos.add(record3);

    //WHEN
    List<Contact> recs = ScvContactsV2Rest.parseContacts(recordDtos);

    //THEN
    Assert.areEqual(3, recs.size(), '3 records should be parsed and mapped');
    //rec1
    Assert.areEqual(CONTACT_ID1, recs[0].Id, 'Id should be parsed and mapped');
    Assert.areEqual(
      CONTACT_NAME1,
      recs[0].LastName,
      'Name should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_EMAIL1,
      recs[0].Email,
      'Email should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_EMAIL1,
      recs[0].Email,
      'Email should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_FIRSTNAME1,
      recs[0].FirstName,
      'FirstName should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_SAL1,
      recs[0].Salutation,
      'Salutation should be parsed and mapped'
    );

    //rec2
    Assert.areEqual(CONTACT_ID2, recs[1].Id, 'Id should be parsed and mapped');
    Assert.areEqual(
      CONTACT_NAME2,
      recs[1].LastName,
      'Name should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_EMAIL2,
      recs[1].Email,
      'Email should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_EMAIL2,
      recs[1].Email,
      'Email should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_FIRSTNAME2,
      recs[1].FirstName,
      'FirstName should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_SAL2,
      recs[1].Salutation,
      'Salutation should be parsed and mapped'
    );

    //rec3
    Assert.areEqual(CONTACT_ID3, recs[2].Id, 'Id should be parsed and mapped');
    Assert.isNull(recs[2].LastName, 'Name should be parsed and mapped as null');
    Assert.isNull(recs[2].Email, 'Email should be parsed and mapped as null');
    Assert.isNull(recs[2].Email, 'Email should be parsed and mapped as null');
    Assert.isNull(
      recs[2].FirstName,
      'FirstName should be parsed and mapped as null'
    );
    Assert.isNull(
      recs[2].Salutation,
      'Salutation should be parsed and mapped as null'
    );
  }

  @IsTest
  public static void itShouldGetResult() {
    //GIVEN
    Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>{
      CONTACT_ID1 => 1.0,
      CONTACT_ID2 => 2.0,
      CONTACT_ID3 => 4.0
    };
    List<ScvResolutionResult> canonicalResults = new List<ScvResolutionResult>();
    canonicalResults.add(
      new ScvResolutionResult(
        CONTACT_ID1,
        CONTACT_UID1,
        CONTACT_ID4,
        new List<ScvRecordError>()
      )
    );
    canonicalResults.add(
      new ScvResolutionResult(
        CONTACT_ID2,
        CONTACT_UID2,
        CONTACT_ID5,
        new List<ScvRecordError>()
      )
    );
    canonicalResults.add(
      new ScvResolutionResult(
        CONTACT_ID3,
        '',
        '',
        new List<ScvRecordError>{
          new ScvRecordError(
            ScvRecordError.customErrorCodeToMsg.get(
              ScvRecordError.Type.NO_CON_NAME
            ),
            String.valueOf(ScvRecordError.Type.NO_CON_NAME),
            new List<String>{ 'LastName' }
          )
        }
      )
    );

    //WHEN
    ScvCommonRest.sourceRecordIdToRetryAttempts = sourceRecordIdToRetryAttempts;
    List<ScvCommonRest.ResponseDto> responseDtos = ScvContactsV2Rest.getResult(
      canonicalResults
    );

    //THEN
    Assert.areEqual(3, responseDtos.size(), '3 results should be returned');
    //Record 1
    Assert.areEqual(
      CONTACT_ID1,
      responseDtos[0].id,
      'Id should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_UID1,
      responseDtos[0].uid,
      'Uid should be parsed and mapped'
    );
    Assert.isFalse(
      responseDtos[0].retryFlag,
      'retryFlag should be parsed, mapped, and false'
    );
    Assert.areEqual(
      sourceRecordIdToRetryAttempts.get(CONTACT_ID1) + 1.0,
      responseDtos[0].attemptCounter,
      'attemptCounter should be parsed, mapped, and correct'
    );
    Assert.areEqual(
      CONTACT_ID4,
      responseDtos[0].masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );

    //Record 2
    Assert.areEqual(
      CONTACT_ID2,
      responseDtos[1].id,
      'Id should be parsed and mapped'
    );
    Assert.areEqual(
      CONTACT_UID2,
      responseDtos[1].uid,
      'Uid should be parsed and mapped'
    );
    Assert.isFalse(
      responseDtos[1].retryFlag,
      'retryFlag should be parsed, mapped, and false'
    );
    Assert.areEqual(
      sourceRecordIdToRetryAttempts.get(CONTACT_ID2) + 1.0,
      responseDtos[1].attemptCounter,
      'attemptCounter should be parsed, mapped, and correct'
    );
    Assert.areEqual(
      CONTACT_ID5,
      responseDtos[1].masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );

    //Record 3
    Assert.areEqual(
      CONTACT_ID3,
      responseDtos[2].id,
      'Id should be parsed and mapped'
    );
    Assert.areEqual('', responseDtos[2].uid, 'Uid should be parsed and mapped');
    Assert.isFalse(
      responseDtos[2].retryFlag,
      'retryFlag should be parsed, mapped, and false'
    );
    Assert.areEqual(
      sourceRecordIdToRetryAttempts.get(CONTACT_ID3) + 1.0,
      responseDtos[2].attemptCounter,
      'attemptCounter should be parsed, mapped, and correct'
    );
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
    Assert.areEqual(
      String.valueOf(ScvRecordError.Type.NO_CON_NAME),
      responseDtos[2].recordErrors[0].errorStatusCode,
      'Error status code should be NO_CON_NAME'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_NAME),
      responseDtos[2].recordErrors[0].errorMessage,
      'Error message should match expected'
    );
    Assert.areEqual(
      1,
      responseDtos[2].recordErrors[0].errorFields.size(),
      'Error fields should have 1 entry'
    );
    Assert.areEqual(
      'LastName',
      responseDtos[2].recordErrors[0].errorFields[0],
      'Error field should be Name'
    );
  }

  @IsTest
  public static void itShouldSerializeResponse() {
    //GIVEN a list of ResponseDtos
    ScvCommonRest.ResponseDto responseDto1 = new ScvCommonRest.ResponseDto(
      CONTACT_ID1,
      CONTACT_UID1,
      0.0,
      CONTACT_ID2,
      new List<ScvRecordError>()
    );

    ScvCommonRest.ResponseDto responseDto2 = new ScvCommonRest.ResponseDto(
      CONTACT_ID3,
      '',
      0.0,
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
      CONTACT_ID4,
      CONTACT_UID2,
      0.0,
      CONTACT_ID5,
      new List<ScvRecordError>()
    );

    //WHEN
    String serializedResponse = ScvContactsV2Rest.serializeResponse(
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
    req.requestURI = '/services/apexrest/v2/bg/scv-contacts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    String result;
    List<ScvCommonRest.ResponseDto> responseDtos;
    System.runAs(testUser) {
      Test.startTest();
      ScvContactsV2Rest.doPost();
      result = res.responseBody.toString();
      Test.stopTest();
      responseDtos = (List<ScvCommonRest.ResponseDto>) JSON.deserialize(
        result,
        List<ScvCommonRest.ResponseDto>.class
      );
    }

    //THEN
    Assert.areEqual(2, responseDtos.size(), '2 results should be returned');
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
    req.requestURI = '/services/apexrest/v2/bg/scv-contacts';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    List<ScvCommonRest.ResponseDto> responseDtos;
    try {
      System.runAs(testUser) {
        Test.startTest();
        ScvContactsV2Rest.doPost();
        String result = res.responseBody.toString();
        Test.stopTest();

        //THEN
        responseDtos = (List<ScvCommonRest.ResponseDto>) JSON.deserialize(
          result,
          List<ScvCommonRest.ResponseDto>.class
        );
      }
    } catch (Exception e) {
      expectedException = e;
    }
    Assert.isNotNull(
      expectedException,
      'A running user with no SCV perms should encounter an exception when running the service'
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
