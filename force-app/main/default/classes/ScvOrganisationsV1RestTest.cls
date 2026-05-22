@IsTest
public with sharing class ScvOrganisationsV1RestTest {
  private static final String URI_PATH = '/services/apexrest/v1/bc/scv-organisations';
  private static final String ACC_ID1 = '63204';
  private static final String ACC_ID2 = '62204';
  private static final String ACC_ID3 = '63299';
  private static final String ACC_ID4 = '54204';
  private static final String ACC_ID5 = '68704';
  private static final String MASTER_CRM_ACC1 = '001RR000011KNed111';
  private static final String MASTER_CRM_ACC2 = '001RR000011KNed111';
  private static final String MASTER_CRM_ACC3 = '001RR000011KNed111';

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

  private static final String RAW_REQUEST1 = '{ "success": true, "data": [ { "cf_innovate_uk_organisation_iukbc_organisation_id": 63204, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "01003142", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Rolls-Royce Plc", "cf_innovate_uk_scv_uid_resolution_attempts": 1, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230488, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "04932371", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Ego Technology", "cf_innovate_uk_scv_uid_resolution_attempts": 2, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 2, "lock_version": 7 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230492, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "16007377", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Aue Natural Limited", "cf_innovate_uk_scv_uid_resolution_attempts": 0, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230498, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Good Wind Software Ltd (GWS)", "cf_innovate_uk_scv_uid_resolution_attempts": 0, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 } ], "total": 4 }';
  private static final String RAW_REQUEST2 = '{"total":0,"success":true}';
  private static final String RAW_RECORDS1 = '[ { "cf_innovate_uk_organisation_iukbc_organisation_id": 63204, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "01003142", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Rolls-Royce Plc", "cf_innovate_uk_scv_uid_resolution_attempts": 1, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230488, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "04932371", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Ego Technology", "cf_innovate_uk_scv_uid_resolution_attempts": 2, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 7, "lock_version": 2 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230492, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "16007377", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Aue Natural Limited", "cf_innovate_uk_scv_uid_resolution_attempts": 0, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 1, "lock_version": 2 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230498, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Good Wind Software Ltd (GWS)", "cf_innovate_uk_scv_uid_resolution_attempts": 0, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 3, "lock_version": 4 } ]';
  private static final String RAW_RECORDS2 = '["No records"]';
  private static final String RAW_RECORDS3 =
    '[ { "cf_innovate_uk_organisation_iukbc_organisation_id": ' +
    ACC_ID1 +
    ', "cf_innovate_uk_organisation_iukbc_organisation_name__name": "' +
    ACC_NAME1 +
    '", "cf_innovate_uk_scv_uid_resolution_attempts": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID1) +
    ', "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": ' +
    ACC_ID2 +
    ', "cf_innovate_uk_organisation_iukbc_organisation_name__name": "' +
    ACC_NAME2 +
    '", "cf_innovate_uk_scv_uid_resolution_attempts": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID2) +
    ', "cf_innovate_uk_scv_uid_resolution_retry": false, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": ' +
    ACC_ID3 +
    ', "cf_innovate_uk_organisation_iukbc_organisation_name__name": "' +
    ACC_NAME3 +
    '", "cf_innovate_uk_scv_uid_resolution_retry": false, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": ' +
    ACC_ID4 +
    ', "cf_innovate_uk_organisation_iukbc_organisation_name__name": "' +
    ACC_NAME4 +
    '", "cf_innovate_uk_scv_uid_resolution_attempts": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID4) +
    ', "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": ' +
    ACC_ID5 +
    ', "cf_innovate_uk_organisation_iukbc_organisation_name__name": "' +
    ACC_NAME5 +
    '" } ]';
  private static final String EXPECTED_SERIALIZED_RESPONSE =
    '[{"Id":"' +
    ACC_ID1 +
    '","SCV_UID__c":"UID-1234","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":1.0,"masterCrmId":"' +
    MASTER_CRM_ACC1 +
    '","recordErrors":[]},{"Id":"' +
    ACC_ID2 +
    '","SCV_UID__c":"","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":1.0,"masterCrmId":"","recordErrors":[{"errorStatusCode":"NO_CON_EMAIL","errorMessage":"' +
    ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_EMAIL) +
    '","errorFields":["Email"]}]},{"Id":"' +
    ACC_ID3 +
    '","SCV_UID__c":"UID-2345","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":1.0,"masterCrmId":"' +
    MASTER_CRM_ACC2 +
    '","recordErrors":[]}]';
  private static final String RAW_REQUEST3 = '{ "success": true, "data": [ { "cf_innovate_uk_organisation_iukbc_organisation_id": 63204, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "01003142", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Rolls-Royce Plc", "cf_innovate_uk_scv_uid_resolution_attempts": 3, "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230488, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "04932371", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Ego Technology", "cf_innovate_uk_scv_uid_resolution_attempts": 0, "cf_innovate_uk_scv_uid_resolution_retry": false, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230492, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "16007377", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Aue Natural Limited", "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2230498, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Good Wind Software Ltd (GWS)", "cf_innovate_uk_scv_uid_resolution_attempts": 1, "id": 13, "lock_version": 5 }, { "cf_innovate_uk_organisation_iukbc_organisation_id": 2255498, "cf_innovate_uk_organisation_iukbc_organisation_reg_no": "16447377", "cf_innovate_uk_organisation_iukbc_organisation_name__name": "Bad Wind Solar Ltd (BWS)", "id": 13, "lock_version": 5 } ], "total": 5 }';
  private static final String RAW_REQUEST4 =
    '{ "success": true, "data": [ { "cf_innovate_uk_organisation_iukbc_organisation_id": ' +
    ACC_ID1 +
    ', "cf_innovate_uk_organisation_iukbc_organisation_name__name": "' +
    ACC_NAME1 +
    '", "cf_innovate_uk_scv_uid_resolution_attempts": ' +
    ID_TO_RETRY_ATTEMPT.get(ACC_ID1) +
    ', "cf_innovate_uk_scv_uid_resolution_retry": true, "id": 13, "lock_version": 5 } ], "total": 1 }';

  @IsTest
  public static void itShouldParseRequest() {
    //GIVEN
    Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(
      RAW_REQUEST1
    );

    //WHEN
    ScvCommonRest.RequestDtoWb request = ScvOrganisationsV1Rest.parseRequestWb(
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
    ScvCommonRest.RequestDtoWb request = ScvOrganisationsV1Rest.parseRequestWb(
      wrapper
    );

    //THEN
    Assert.areEqual(0, request.total, '0 records should be parsed');
    Assert.areEqual(true, request.success, '  success should be true');
    Assert.areEqual(0, request.data.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoWb request = new ScvCommonRest.RequestDtoWb();
    request.total = 4;
    request.success = true;
    request.data = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS1);

    //WHEN
    List<ScvOrganisationsV1Rest.RecordDto> parsedAccDtos = ScvOrganisationsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(4, parsedAccDtos.size(), '4 records should be parsed');
    //Rec1
    ScvOrganisationsV1Rest.RecordDto rec1 = parsedAccDtos[0];
    Assert.areEqual(
      'Rolls-Royce Plc',
      rec1.organisation_name,
      'Name should be parsed'
    );
    Assert.areEqual('63204', rec1.organisation_id, 'Id should be parsed');
    Assert.areEqual(
      '01003142',
      rec1.organisation_reg_no,
      'Company Reg should be parsed'
    );
    Assert.areEqual(13, rec1.wbId, 'Id should be parsed');
    Assert.areEqual(5, rec1.lock_version, 'Lock version should be parsed');
    //Rec2
    ScvOrganisationsV1Rest.RecordDto rec2 = parsedAccDtos[1];
    Assert.areEqual(
      'Ego Technology',
      rec2.organisation_name,
      'Name should be parsed'
    );
    Assert.areEqual('2230488', rec2.organisation_id, 'Id should be parsed');
    Assert.areEqual(
      '04932371',
      rec2.organisation_reg_no,
      'Company Reg should be parsed'
    );
    Assert.areEqual(7, rec2.wbId, 'Id should be parsed');
    Assert.areEqual(2, rec2.lock_version, 'Lock version should be parsed');
    //Rec3
    ScvOrganisationsV1Rest.RecordDto rec3 = parsedAccDtos[2];
    Assert.areEqual(
      'Aue Natural Limited',
      rec3.organisation_name,
      'Name should be parsed'
    );
    Assert.areEqual('2230492', rec3.organisation_id, 'Id should be parsed');
    Assert.areEqual(
      '16007377',
      rec3.organisation_reg_no,
      'Company Reg should be parsed'
    );
    Assert.areEqual(1, rec3.wbId, 'Id should be parsed');
    Assert.areEqual(2, rec3.lock_version, 'Lock version should be parsed');
    //Rec4
    ScvOrganisationsV1Rest.RecordDto rec4 = parsedAccDtos[3];
    Assert.areEqual(
      'Good Wind Software Ltd (GWS)',
      rec4.organisation_name,
      'Name should be parsed'
    );
    Assert.areEqual('2230498', rec4.organisation_id, 'Id should be parsed');
    Assert.areEqual(
      '',
      rec4.organisation_reg_no,
      'Company Reg should be parsed'
    );
    Assert.areEqual(3, rec4.wbId, 'Id should be parsed');
    Assert.areEqual(4, rec4.lock_version, 'Lock version should be parsed');
  }

  @IsTest
  public static void itShouldParseRequestRecordsNoRecords() {
    //GIVEN
    ScvCommonRest.RequestDtoWb request = new ScvCommonRest.RequestDtoWb();
    request.total = 0;
    request.success = true;
    request.data = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS2);

    //WHEN
    List<ScvOrganisationsV1Rest.RecordDto> parsedAccDtos = ScvOrganisationsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(0, parsedAccDtos.size(), '0 records should be parsed');
  }

  @IsTest
  public static void itShouldParseAccounts() {
    //GIVEN
    List<ScvOrganisationsV1Rest.RecordDto> recordDtos = new List<ScvOrganisationsV1Rest.RecordDto>();
    ScvOrganisationsV1Rest.RecordDto record1 = new ScvOrganisationsV1Rest.RecordDto();
    record1.organisation_id = ACC_ID1;
    record1.organisation_name = ACC_NAME1;
    record1.organisation_reg_no = ACC_COMP_REG1;
    recordDtos.add(record1);

    ScvOrganisationsV1Rest.RecordDto record2 = new ScvOrganisationsV1Rest.RecordDto();
    record2.organisation_id = ACC_ID2;
    record2.organisation_name = ACC_NAME2;
    record2.organisation_reg_no = ACC_COMP_REG2;
    recordDtos.add(record2);

    ScvOrganisationsV1Rest.RecordDto record3 = new ScvOrganisationsV1Rest.RecordDto();
    record3.organisation_id = ACC_ID3;
    recordDtos.add(record3);

    //WHEN
    List<Account> accs = ScvOrganisationsV1Rest.parseRecords(recordDtos);

    //THEN
    Assert.areEqual(3, accs.size(), '3 records should be parsed and mapped');
    Assert.areEqual(
      ACC_ID1,
      accs[0].AccountSource__c,
      'Id should be parsed and mapped'
    );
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
    Assert.areEqual(
      ACC_ID2,
      accs[1].AccountSource__c,
      'Id should be parsed and mapped'
    );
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
    Assert.areEqual(
      ACC_ID3,
      accs[2].AccountSource__c,
      'Id should be parsed and mapped'
    );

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
      MASTER_CRM_ACC1,
      new List<ScvRecordError>()
    );

    ScvCommonRest.ResponseDto responseDto2 = new ScvCommonRest.ResponseDto(
      ACC_ID2,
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
      MASTER_CRM_ACC2,
      new List<ScvRecordError>()
    );

    //WHEN
    String serializedResponse = ScvOrganisationsV1Rest.serializeResponse(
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
    req.requestURI = URI_PATH;

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    String result;
    List<ScvCommonRest.ResponseDtoWb> responseDtos;
    System.runAs(testUser) {
      Test.startTest();
      ScvOrganisationsV1Rest.doPost();
      result = res.responseBody.toString();
      Test.stopTest();

      //THEN
      responseDtos = (List<ScvCommonRest.ResponseDtoWb>) JSON.deserialize(
        result,
        List<ScvCommonRest.ResponseDtoWb>.class
      );
    }

    Assert.areEqual(
      4,
      responseDtos.size(),
      'Should be 4 results should be returned'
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
    req.requestURI = URI_PATH;

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    String result;
    List<ScvCommonRest.ResponseDto> responseDtos;
    try {
      System.runAs(testUser) {
        Test.startTest();
        ScvOrganisationsV1Rest.doPost();
        result = res.responseBody.toString();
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

  @IsTest
  public static void itShouldDoPostParseErrorHandlingFields() {
    //GIVEN
    User testUser = getTestUserWithScvIntegrationPerms();
    //- a request
    RestRequest req = new RestRequest();
    req.requestBody = Blob.valueOf(RAW_REQUEST3);
    req.httpMethod = 'POST';
    req.requestURI = URI_PATH;

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    //WHEN - the endpoint is called
    String result;
    List<ScvCommonRest.ResponseDto> responseDtos;
    System.runAs(testUser) {
      Test.startTest();
      ScvOrganisationsV1Rest.doPost();
      result = res.responseBody.toString();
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
    req.requestURI = URI_PATH;

    RestResponse res = new RestResponse();

    RestContext.request = req;
    RestContext.response = res;

    String result;
    List<ScvCommonRest.ResponseDto> responseDtos;
    String expected;
    System.runAs(testUser) {
      Account acc = new Account(Name = ACC_NAME1);
      insert acc;
      acc = [SELECT Id, SCV_UID__c FROM Account WHERE Id = :acc.Id];

      expected =
        '[{"recordId":"' +
        ACC_ID1 +
        '","SCV_UID__c":"' +
        acc.SCV_UID__c +
        '","SCV_UID_Resolution_Retry__c":false,"SCV_UID_Resolution_Attempts__c":' +
        (ID_TO_RETRY_ATTEMPT.get(ACC_ID1) + 1.0) +
        ',"masterCrmId":"' +
        acc.Id +
        '","id":13,"lock_version":5,"recordErrors":[]}] ';

      //WHEN - the endpoint is called
      Test.startTest();
      ScvOrganisationsV1Rest.doPost();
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
    ScvCommonRest.RequestDtoWb request = new ScvCommonRest.RequestDtoWb();
    request.total = 5;
    request.success = true;
    request.data = (List<Object>) JSON.deserializeUntyped(RAW_RECORDS3);

    //WHEN
    List<ScvOrganisationsV1Rest.RecordDto> parsedAccDtos = ScvOrganisationsV1Rest.parseRequestRecords(
      request
    );

    //THEN
    Assert.areEqual(5, parsedAccDtos.size(), '5 records should be parsed');
    ///record 1
    Assert.areEqual(
      ACC_ID1,
      parsedAccDtos[0].organisation_id,
      'Id should be parsed'
    );
    Assert.areEqual(
      ACC_NAME1,
      parsedAccDtos[0].organisation_name,
      'Name should be parsed'
    );
    Assert.isTrue(
      parsedAccDtos[0].scv_uid_resolution_retry,
      'Retry flag should be true'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID1),
      parsedAccDtos[0].scv_uid_resolution_attempts,
      'Resolution attempts should be parsed'
    );
    ///record 2
    Assert.areEqual(
      ACC_ID2,
      parsedAccDtos[1].organisation_id,
      'Id should be parsed'
    );
    Assert.areEqual(
      ACC_NAME2,
      parsedAccDtos[1].organisation_name,
      'Name should be parsed'
    );
    Assert.isFalse(
      parsedAccDtos[1].scv_uid_resolution_retry,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID2),
      parsedAccDtos[1].scv_uid_resolution_attempts,
      'Resolution attempts should be parsed'
    );
    ///record 3
    Assert.areEqual(
      ACC_ID3,
      parsedAccDtos[2].organisation_id,
      'Id should be parsed'
    );
    Assert.areEqual(
      ACC_NAME3,
      parsedAccDtos[2].organisation_name,
      'Name should be parsed'
    );
    Assert.isFalse(
      parsedAccDtos[2].scv_uid_resolution_retry,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID3),
      parsedAccDtos[2].scv_uid_resolution_attempts,
      'Resolution attempts should be parsed'
    );
    ///record 4
    Assert.areEqual(
      ACC_ID4,
      parsedAccDtos[3].organisation_id,
      'Id should be parsed'
    );
    Assert.areEqual(
      ACC_NAME4,
      parsedAccDtos[3].organisation_name,
      'Name should be parsed'
    );
    Assert.isFalse(
      parsedAccDtos[3].scv_uid_resolution_retry,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID4),
      parsedAccDtos[3].scv_uid_resolution_attempts,
      'Resolution attempts should be parsed'
    );
    ///record 5
    Assert.areEqual(
      ACC_ID5,
      parsedAccDtos[4].organisation_id,
      'Id should be parsed'
    );
    Assert.areEqual(
      ACC_NAME5,
      parsedAccDtos[4].organisation_name,
      'Name should be parsed'
    );
    Assert.isFalse(
      parsedAccDtos[4].scv_uid_resolution_retry,
      'Retry flag should be false'
    );
    Assert.areEqual(
      ID_TO_RETRY_ATTEMPT.get(ACC_ID5),
      parsedAccDtos[4].scv_uid_resolution_attempts,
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
