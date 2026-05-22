@IsTest
public with sharing class ScvPersonsV1RestTest {
  private static final String RAW_REQUEST1 = '{"success":true,"data":[{"cf_innovate_uk_person_iukbc_employer_id":1,"cf_innovate_uk_person_iukbc_first_name":"Kate","cf_innovate_uk_person_iukbc_last_name":"Wheatstone","cf_innovate_uk_person_iukbc_person_email__name":"kate.wheatstone@iukbc.org.uk","cf_innovate_uk_person_iukbc_salutation":"Ms","cf_innovate_uk_person_iukbc_person_id":439120,"cf_innovate_uk_person_scv_uid_organisation":"IUKO-000014","cf_innovate_uk_person_scv_uid_resolution_attempts":2,"cf_innovate_uk_person_scv_uid_resolution_retry":true,"id":20,"lock_version":25},{"cf_innovate_uk_person_iukbc_employer_id":299578,"cf_innovate_uk_person_iukbc_first_name":"Ian","cf_innovate_uk_person_iukbc_last_name":"Stubbs","cf_innovate_uk_person_iukbc_person_email__name":"ian.stubbs@footanstey.com","cf_innovate_uk_person_iukbc_salutation":"Sir","cf_innovate_uk_person_iukbc_person_id":358888,"cf_innovate_uk_person_scv_uid_organisation":"","cf_innovate_uk_person_scv_uid_resolution_attempts":1,"cf_innovate_uk_person_scv_uid_resolution_retry":true,"id":30,"lock_version":35},{"cf_innovate_uk_person_iukbc_employer_id":37628,"cf_innovate_uk_person_iukbc_first_name":"Andrea","cf_innovate_uk_person_iukbc_last_name":"King","cf_innovate_uk_person_iukbc_person_email__name":"andrea.king@askhelios.com","cf_innovate_uk_person_iukbc_person_id":207580,"cf_innovate_uk_person_scv_uid_organisation":"","cf_innovate_uk_person_scv_uid_resolution_attempts":0,"cf_innovate_uk_person_scv_uid_resolution_retry":false,"id":200,"lock_version":205},{"cf_innovate_uk_person_iukbc_employer_id":null,"cf_innovate_uk_person_iukbc_first_name":"Michael","cf_innovate_uk_person_iukbc_last_name":"Beck","cf_innovate_uk_person_iukbc_person_email__name":"michael-beck@virginmedia.com","cf_innovate_uk_person_iukbc_person_id":331350,"cf_innovate_uk_person_scv_uid_organisation":"","id":9,"lock_version":99}],"total":4}';
  private static final String RAW_REQUEST2 = '{"total":0,"success":true}';
  private static final String RAW_RECORDS1 = '[{"cf_innovate_uk_person_iukbc_employer_id":1,"cf_innovate_uk_person_iukbc_first_name":"Kate","cf_innovate_uk_person_iukbc_last_name":"Wheatstone","cf_innovate_uk_person_iukbc_person_email__name":"kate.wheatstone@iukbc.org.uk","cf_innovate_uk_person_iukbc_salutation":"Ms","cf_innovate_uk_person_iukbc_person_id":439120,"cf_innovate_uk_person_scv_uid_organisation":"IUKO-000014","cf_innovate_uk_person_scv_uid_resolution_attempts":2,"cf_innovate_uk_person_scv_uid_resolution_retry":true,"id":5,"lock_version":10},{"cf_innovate_uk_person_iukbc_employer_id":299578,"cf_innovate_uk_person_iukbc_first_name":"Ian","cf_innovate_uk_person_iukbc_last_name":"Stubbs","cf_innovate_uk_person_iukbc_person_email__name":"ian.stubbs@footanstey.com","cf_innovate_uk_person_iukbc_salutation":"Sir","cf_innovate_uk_person_iukbc_person_id":358888,"cf_innovate_uk_person_scv_uid_organisation":"","cf_innovate_uk_person_scv_uid_resolution_attempts":1,"cf_innovate_uk_person_scv_uid_resolution_retry":true,"id":15,"lock_version":20},{"cf_innovate_uk_person_iukbc_employer_id":37628,"cf_innovate_uk_person_iukbc_first_name":"Andrea","cf_innovate_uk_person_iukbc_last_name":"King","cf_innovate_uk_person_iukbc_person_email__name":"andrea.king@askhelios.com","cf_innovate_uk_person_iukbc_person_id":207580,"cf_innovate_uk_person_scv_uid_organisation":"","cf_innovate_uk_person_scv_uid_resolution_attempts":0,"cf_innovate_uk_person_scv_uid_resolution_retry":false,"id":25,"lock_version":30},{"cf_innovate_uk_person_iukbc_employer_id":null,"cf_innovate_uk_person_iukbc_first_name":"Michael","cf_innovate_uk_person_iukbc_last_name":"Beck","cf_innovate_uk_person_iukbc_person_email__name":"michael-beck@virginmedia.com","cf_innovate_uk_person_iukbc_person_id":331350,"cf_innovate_uk_person_scv_uid_organisation":"","cf_innovate_uk_person_scv_uid_resolution_attempts":0,"cf_innovate_uk_person_scv_uid_resolution_retry":false,"id":35,"lock_version":40}]';
  private static final String RAW_RECORDS2 = '["No records"]';
  private static final String CONTACT_ID1 = '439120';
  private static final String CONTACT_ID2 = '358888';
  private static final String CONTACT_ID3 = '207580';
  private static final String CONTACT_ID4 = '331350';
  private static final String CONTACT_ID5 = '331359';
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
    '[ {  "recordId" : "' +
    CONTACT_ID1 +
    '",  "SCV_UID__c" : "' +
    CONTACT_UID1 +
    '","SCV_UID_Resolution_Retry__c": false, "SCV_UID_Resolution_Attempts__c": 0.0,  "masterCrmId" : "' +
    CONTACT_ID2 +
    '","id":5,"lock_version":10,  "recordErrors" : [ ]}, {  "recordId" : "' +
    CONTACT_ID3 +
    '",  "SCV_UID__c" : "","SCV_UID_Resolution_Retry__c": false, "SCV_UID_Resolution_Attempts__c": 0.0,  "masterCrmId" : "","id":15,"lock_version":20,  "recordErrors" : [ {    "errorStatusCode" : "NO_CON_EMAIL",   "errorMessage" : "' +
    ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_EMAIL) +
    '",    "errorFields" : [ "Email" ]  } ]}, {  "recordId" : "' +
    CONTACT_ID4 +
    '",  "SCV_UID__c" : "' +
    CONTACT_UID2 +
    '","SCV_UID_Resolution_Retry__c": false, "SCV_UID_Resolution_Attempts__c": 0.0,  "masterCrmId" : "' +
    CONTACT_ID5 +
    '", "id":25,"lock_version":30, "recordErrors" : [ ]} ]';

  @IsTest
  public static void itShouldParseRequest() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST1
    );

    //WHEN
    ScvCommonRest.RequestDtoWb request = ScvPersonsV1Rest.parseRequestWb(
      wrapper
    );

    //THEN
    Assert.areEqual(4, request.total, 'total should be 4');
    Assert.areEqual(true, request.success, 'success should be true');
    Assert.areEqual(4, request.data.size(), '4 records should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestNoRecords() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST2
    );

    //WHEN
    ScvCommonRest.RequestDtoWb request = ScvPersonsV1Rest.parseRequestWb(
      wrapper
    );

    //THEN
    Assert.areEqual(0, request.total, '0 records should be parsed');
    Assert.areEqual(true, request.success, 'done should be true');
    Assert.areEqual(0, request.data.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoWb request = new ScvCommonRest.RequestDtoWb();
    request.total = 1;
    request.success = true;
    request.data = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS1);

    //WHEN
    List<ScvPersonsV1Rest.RecordDto> parsedRecDtos = ScvPersonsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(4, parsedRecDtos.size(), '4 records should be parsed');

    //Rec 1
    ScvPersonsV1Rest.RecordDto record1 = parsedRecDtos[0];
    Assert.areEqual('Kate', record1.first_name, 'FirstName should be parsed');
    Assert.areEqual(
      'Wheatstone',
      record1.last_name,
      'LastName should be parsed'
    );

    Assert.areEqual('439120', record1.person_id, 'Id should be parsed');

    Assert.areEqual(
      'kate.wheatstone@iukbc.org.uk',
      record1.person_email,
      'person_email should be parsed'
    );

    Assert.areEqual('Ms', record1.salutation, 'Salutation should be parsed');
    Assert.isTrue(
      ScvPersonsV1Rest.sourceRecordIdToParentUid.containsKey('439120'),
      'sourceRecordIdToParentUid should contain the key'
    );
    Assert.areEqual(
      'IUKO-000014',
      ScvPersonsV1Rest.sourceRecordIdToParentUid.get('439120'),
      'sourceRecordIdToParentUid should contain the value'
    );
    Assert.areEqual(
      true,
      record1.scv_uid_resolution_retry,
      'scv_uid_resolution_retry should be parsed'
    );
    Assert.areEqual(
      2,
      record1.scv_uid_resolution_attempts,
      'scv_uid_resolution_attempts should be parsed'
    );
    Assert.areEqual(5, record1.wbId, 'The workbook Id should be parsed');
    Assert.areEqual(
      10,
      record1.lock_version,
      'The lock version should be parsed'
    );

    //Rec 2
    ScvPersonsV1Rest.RecordDto record2 = parsedRecDtos[1];
    Assert.areEqual('Ian', record2.first_name, 'FirstName should be parsed');
    Assert.areEqual('Stubbs', record2.last_name, 'LastName should be parsed');

    Assert.areEqual('358888', record2.person_id, 'Id should be parsed');

    Assert.areEqual(
      'ian.stubbs@footanstey.com',
      record2.person_email,
      'person_email should be parsed'
    );

    Assert.areEqual('Sir', record2.salutation, 'Salutation should be parsed');
    Assert.isFalse(
      ScvPersonsV1Rest.sourceRecordIdToParentUid.containsKey('358888'),
      'sourceRecordIdToParentUid should NOT contain the key (because no org uid was supplied)'
    );
    Assert.areEqual(
      true,
      record2.scv_uid_resolution_retry,
      'scv_uid_resolution_retry should be parsed'
    );
    Assert.areEqual(
      1,
      record2.scv_uid_resolution_attempts,
      'scv_uid_resolution_attempts should be parsed'
    );
    Assert.areEqual(15, record2.wbId, 'The workbook Id should be parsed');
    Assert.areEqual(
      20,
      record2.lock_version,
      'The lock version should be parsed'
    );
    //Rec 3
    ScvPersonsV1Rest.RecordDto record3 = parsedRecDtos[2];
    Assert.areEqual('Andrea', record3.first_name, 'FirstName should be parsed');
    Assert.areEqual('King', record3.last_name, 'LastName should be parsed');

    Assert.areEqual('207580', record3.person_id, 'Id should be parsed');

    Assert.areEqual(
      'andrea.king@askhelios.com',
      record3.person_email,
      'person_email should be parsed'
    );

    Assert.isNull(record3.salutation, 'Salutation should be null');
    Assert.isFalse(
      ScvPersonsV1Rest.sourceRecordIdToParentUid.containsKey('207580'),
      'sourceRecordIdToParentUid should NOT contain the key (because no org uid was supplied)'
    );
    Assert.areEqual(
      false,
      record3.scv_uid_resolution_retry,
      'scv_uid_resolution_retry should be parsed'
    );
    Assert.areEqual(
      0,
      record3.scv_uid_resolution_attempts,
      'scv_uid_resolution_attempts should be parsed'
    );
    Assert.areEqual(25, record3.wbId, 'The workbook Id should be parsed');
    Assert.areEqual(
      30,
      record3.lock_version,
      'The lock version should be parsed'
    );
    //Rec 4
    ScvPersonsV1Rest.RecordDto record4 = parsedRecDtos[3];
    Assert.areEqual(
      'Michael',
      record4.first_name,
      'FirstName should be parsed'
    );
    Assert.areEqual('Beck', record4.last_name, 'LastName should be parsed');

    Assert.areEqual('331350', record4.person_id, 'Id should be parsed');

    Assert.areEqual(
      'michael-beck@virginmedia.com',
      record4.person_email,
      'person_email should be parsed'
    );

    Assert.isNull(record4.salutation, 'Salutation should be null');
    Assert.isFalse(
      ScvPersonsV1Rest.sourceRecordIdToParentUid.containsKey('331350v'),
      'sourceRecordIdToParentUid should NOT contain the key (because no org uid was supplied)'
    );
    Assert.areEqual(
      false,
      record4.scv_uid_resolution_retry,
      'scv_uid_resolution_retry should be parsed'
    );
    Assert.areEqual(
      0,
      record4.scv_uid_resolution_attempts,
      'scv_uid_resolution_attempts should be parsed'
    );
    Assert.areEqual(35, record4.wbId, 'The workbook Id should be parsed');
    Assert.areEqual(
      40,
      record4.lock_version,
      'The lock version should be parsed'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //False-positive
  @IsTest
  public static void itShouldParseRequestRecords_noRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoWb request = new ScvCommonRest.RequestDtoWb();
    request.total = 6;
    request.success = true;
    request.data = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS2);

    //WHEN
    List<ScvPersonsV1Rest.RecordDto> parsedRecDtos = ScvPersonsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(0, parsedRecDtos.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseContacts() {
    //GIVEN

    List<ScvPersonsV1Rest.RecordDto> recordDtos = new List<ScvPersonsV1Rest.RecordDto>();
    ScvPersonsV1Rest.RecordDto record1 = new ScvPersonsV1Rest.RecordDto();
    record1.person_id = CONTACT_ID1;
    record1.last_name = CONTACT_NAME1;
    record1.person_email = CONTACT_EMAIL1;
    record1.first_name = CONTACT_FIRSTNAME1;
    record1.salutation = CONTACT_SAL1;
    record1.scv_uid_resolution_attempts = 1;
    record1.scv_uid_resolution_retry = true;
    recordDtos.add(record1);

    ScvPersonsV1Rest.RecordDto record2 = new ScvPersonsV1Rest.RecordDto();
    record2.person_id = CONTACT_ID2;
    record2.last_name = CONTACT_NAME2;
    record2.person_email = CONTACT_EMAIL2;
    record2.first_name = CONTACT_FIRSTNAME2;
    record2.salutation = CONTACT_SAL2;
    record2.scv_uid_resolution_attempts = 1;
    record2.scv_uid_resolution_retry = true;
    recordDtos.add(record2);

    ScvPersonsV1Rest.RecordDto record3 = new ScvPersonsV1Rest.RecordDto();
    record3.person_id = CONTACT_ID3;
    record3.scv_uid_resolution_attempts = 0;
    record3.scv_uid_resolution_retry = false;
    recordDtos.add(record3);

    //WHEN
    List<Contact> recs = ScvPersonsV1Rest.parseContacts(recordDtos);

    //THEN
    Assert.areEqual(3, recs.size(), '3 records should be parsed and mapped');
    //rec1
    Assert.areEqual(
      CONTACT_ID1,
      recs[0].ContactSource__c,
      'Id should be parsed and mapped'
    );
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
      recs[0].Email__c,
      'Email__c should be parsed and mapped'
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
    Assert.areEqual(
      CONTACT_ID2,
      recs[1].ContactSource__c,
      'Id should be parsed and mapped'
    );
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
      recs[1].Email__c,
      'Email__c should be parsed and mapped'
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
    Assert.areEqual(
      CONTACT_ID3,
      recs[2].ContactSource__c,
      'Id should be parsed and mapped'
    );
    Assert.isNull(recs[2].LastName, 'Name should be parsed and mapped as null');
    Assert.isNull(recs[2].Email, 'Email should be parsed and mapped as null');
    Assert.isNull(
      recs[2].Email__c,
      'Email__c should be parsed and mapped as null'
    );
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

    Map<String, Decimal> sourceRecordIdToId = new Map<String, Decimal>{
      CONTACT_ID1 => 5,
      CONTACT_ID2 => 15,
      CONTACT_ID3 => 25
    };

    Map<String, Decimal> sourceRecordIdToLockVersion = new Map<String, Decimal>{
      CONTACT_ID1 => 10,
      CONTACT_ID2 => 20,
      CONTACT_ID3 => 30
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
    ScvCommonRest.sourceRecordIdToId = sourceRecordIdToId;
    ScvCommonRest.sourceRecordIdToLockVersion = sourceRecordIdToLockVersion;
    List<ScvCommonRest.ResponseDtoWb> responseDtos = ScvPersonsV1Rest.getResultWb(
      canonicalResults
    );

    //THEN
    Assert.areEqual(3, responseDtos.size(), '3 results should be returned');
    //Record 1
    ScvCommonRest.ResponseDtoWb record1 = responseDtos[0];
    Assert.areEqual(CONTACT_ID1, record1.id, 'Id should be parsed and mapped');
    Assert.areEqual(
      CONTACT_UID1,
      record1.uid,
      'Uid should be parsed and mapped'
    );
    Assert.isFalse(
      record1.retryFlag,
      'retryFlag should be parsed, mapped, and false'
    );
    Assert.areEqual(
      sourceRecordIdToRetryAttempts.get(CONTACT_ID1) + 1.0,
      record1.attemptCounter,
      'attemptCounter should be parsed, mapped, and correct'
    );
    Assert.areEqual(
      CONTACT_ID4,
      record1.masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );
    Assert.areEqual(5, record1.wbId, 'workbook Id should be parsed and mapped');
    Assert.areEqual(
      10,
      record1.lockVersion,
      'lock version should be parsed and mapped'
    );

    //Record 2
    ScvCommonRest.ResponseDtoWb record2 = responseDtos[1];
    Assert.areEqual(CONTACT_ID2, record2.id, 'Id should be parsed and mapped');
    Assert.areEqual(
      CONTACT_UID2,
      record2.uid,
      'Uid should be parsed and mapped'
    );
    Assert.isFalse(
      record2.retryFlag,
      'retryFlag should be parsed, mapped, and false'
    );
    Assert.areEqual(
      sourceRecordIdToRetryAttempts.get(CONTACT_ID2) + 1.0,
      record2.attemptCounter,
      'attemptCounter should be parsed, mapped, and correct'
    );
    Assert.areEqual(
      CONTACT_ID5,
      record2.masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );
    Assert.areEqual(
      15,
      record2.wbId,
      'workbook Id should be parsed and mapped'
    );
    Assert.areEqual(
      20,
      record2.lockVersion,
      'lock version should be parsed and mapped'
    );

    //Record 3
    ScvCommonRest.ResponseDtoWb record3 = responseDtos[2];
    Assert.areEqual(CONTACT_ID3, record3.id, 'Id should be parsed and mapped');
    Assert.areEqual('', responseDtos[2].uid, 'Uid should be parsed and mapped');
    Assert.isFalse(
      record3.retryFlag,
      'retryFlag should be parsed, mapped, and false'
    );
    Assert.areEqual(
      sourceRecordIdToRetryAttempts.get(CONTACT_ID3) + 1.0,
      record3.attemptCounter,
      'attemptCounter should be parsed, mapped, and correct'
    );
    Assert.areEqual(
      '',
      record3.masterCrmId,
      'MasterCrmId should be parsed and mapped'
    );
    Assert.areEqual(
      1,
      record3.recordErrors.size(),
      '1 error should be returned'
    );
    Assert.areEqual(
      String.valueOf(ScvRecordError.Type.NO_CON_NAME),
      record3.recordErrors[0].errorStatusCode,
      'Error status code should be NO_CON_NAME'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_NAME),
      record3.recordErrors[0].errorMessage,
      'Error message should match expected'
    );
    Assert.areEqual(
      1,
      record3.recordErrors[0].errorFields.size(),
      'Error fields should have 1 entry'
    );
    Assert.areEqual(
      'LastName',
      record3.recordErrors[0].errorFields[0],
      'Error field should be Name'
    );
    Assert.areEqual(
      25,
      record3.wbId,
      'workbook Id should be parsed and mapped'
    );
    Assert.areEqual(
      30,
      record3.lockVersion,
      'lock version should be parsed and mapped'
    );
  }

  @IsTest
  public static void itShouldSerializeResponse() {
    //GIVEN a list of ResponseDtos
    ScvCommonRest.ResponseDtoWb responseDto1 = new ScvCommonRest.ResponseDtoWb(
      CONTACT_ID1,
      CONTACT_UID1,
      0.0,
      CONTACT_ID2,
      5,
      10,
      new List<ScvRecordError>()
    );

    ScvCommonRest.ResponseDtoWb responseDto2 = new ScvCommonRest.ResponseDtoWb(
      CONTACT_ID3,
      '',
      0.0,
      '',
      15,
      20,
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

    ScvCommonRest.ResponseDtoWb responseDto3 = new ScvCommonRest.ResponseDtoWb(
      CONTACT_ID4,
      CONTACT_UID2,
      0.0,
      CONTACT_ID5,
      25,
      30,
      new List<ScvRecordError>()
    );

    //WHEN
    String serializedResponse = ScvPersonsV1Rest.serializeResponse(
      new List<ScvCommonRest.ResponseDtoWb>{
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
    req.requestURI = '/services/apexrest/v1/bc/scv-persons';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    String result;
    List<ScvCommonRest.ResponseDtoWb> responseDtos;
    System.runAs(testUser) {
      Test.startTest();
      ScvPersonsV1Rest.doPost();
      result = res.responseBody.toString();
      Test.stopTest();

      //THEN
      responseDtos = (List<ScvCommonRest.ResponseDtoWb>) JSON.deserialize(
        result,
        List<ScvCommonRest.ResponseDtoWb>.class
      );
    }

    Assert.areEqual(4, responseDtos.size(), '4 results should be returned');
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
    req.requestURI = '/services/apexrest/v1/bc/scv-persons';

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    String result;
    List<ScvCommonRest.ResponseDtoWb> responseDtos;
    try {
      System.runAs(testUser) {
        Test.startTest();
        ScvPersonsV1Rest.doPost();
        result = res.responseBody.toString();
        Test.stopTest();

        //THEN
        responseDtos = (List<ScvCommonRest.ResponseDtoWb>) JSON.deserialize(
          result,
          List<ScvCommonRest.ResponseDtoWb>.class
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
