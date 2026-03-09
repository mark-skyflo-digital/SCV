@RestResource(urlMapping='/v1/bg/scv-accounts')
global with sharing class ScvAccountsV1Rest {
  @HttpPost
  global static void doPost() {
    String raw = RestContext.request.requestBody.toString();
    System.debug('raw: ' + raw);
    RequestDto request = parseRequest(
      (Map<String, Object>) JSON.deserializeUntyped(raw)
    );
    System.debug('request: ' + request);

    //TODO- check request != null and request.records != null

    //Convert request raw records into Account DTOs
    List<ScvAccountRecordDto> parsedAccDtos = parseRequestRecords(request);
    System.debug('parsedAccDtos: ' + parsedAccDtos);

    //Convert Account DTOs into a canonical Account records
    List<Account> parsedAccounts = parseAccounts(parsedAccDtos);
    System.debug('parsedAccounts: ' + parsedAccounts);

    //Get canonical results
    List<ScvResolutionResult> canonicalResults = new ScvUidResolutionService(
        getScvRecordValidator(),
        new ScvAccountMatcher(),
        new ScvAccountSelector()
      )
      .getResolvedUids(parsedAccounts);

    //Convert canonical results to response DTO
    List<ResponseDto> results = getResult(canonicalResults);
    //List<ResponseDto> results = getMockResult(request);

    //prepare and send response
    RestContext.response.addHeader('Content-Type', 'application/json');
    RestContext.response.responseBody = Blob.valueOf(
      serializeResponse(results)
    );
  }

  //Utils
  @TestVisible
  private static String serializeResponse(List<ResponseDto> results) {
    JSONGenerator gen = JSON.createGenerator(true);
    gen.writeStartArray();

    for (ResponseDto rDto : results) {
      gen.writeStartObject();
      gen.writeStringField('Id', rDto?.id ?? '');
      gen.writeStringField('SCV_UID__c', rDto?.uid ?? '');
      gen.writeStringField('masterCrmId', rDto?.masterCrmId ?? '');
      gen.writeFieldName('recordErrors');
      gen.writeObject(rDto?.recordErrors);
      gen.writeEndObject();
    }
    gen.writeEndArray();

    return gen.getAsString();
  }

  @TestVisible
  private static List<ResponseDto> getResult(
    List<ScvResolutionResult> canonicalResults
  ) {
    List<ResponseDto> result = new List<ResponseDto>();
    for (ScvResolutionResult canonicalResult : canonicalResults) {
      result.add(
        new ResponseDto(
          canonicalResult.Id,
          canonicalResult.resolvedRecordUid,
          canonicalResult.masterCrmId,
          canonicalResult.recordErrors
        )
      );
    }
    return result;
  }

  @TestVisible
  private static List<Account> parseAccounts(
    List<ScvAccountRecordDto> recordDtos
  ) {
    List<Account> result = new List<Account>();
    //System.debug('recordDtos: ' + recordDtos);
    for (ScvAccountRecordDto rDto : recordDtos) {
      Account acc = new Account();
      acc.Id = rDto.Id;
      acc.Name = rDto.Name;
      acc.AccountNumber = rDto.Company_Registration_Number_c;
      result.add(acc);
    }
    return result;
  }

  @TestVisible
  private static List<ScvAccountRecordDto> parseRequestRecords(
    RequestDto request
  ) {
    List<ScvAccountRecordDto> result = new List<ScvAccountRecordDto>();
    for (Object recordObj : request.records) {
      if (!(recordObj instanceof Map<String, Object>)) {
        continue;
      }
      Map<String, Object> record = (Map<String, Object>) recordObj;
      //EXPLICIT MAPPING FROM JSON TO DTO
      //TODO - could optionally map straight into canonical record (Account.SObject)
      ScvAccountRecordDto rDto = new ScvAccountRecordDto();
      rDto.Id = (String) record.get('Id');
      rDto.Name = (String) record.get('Name');
      rDto.Company_Registration_Number_c = (String) record.get(
        'Company_Registration_Number__c'
      );
      result.add(rDto);
    }

    return result;
  }

  @TestVisible
  private static RequestDto parseRequest(Map<String, Object> wrapper) {
    RequestDto request = new RequestDto();
    request.totalSize = (Integer) wrapper.get('totalSize');
    request.done = (Boolean) wrapper.get('done');
    request.records = (List<Object>) wrapper.get('records');
    if (request.records == null) {
      request.records = new List<Object>();
    }
    return request;
  }

  private static ScvRecordValidator getScvRecordValidator() {
    return new ScvGenericValidator(
      Account.SObjectType,
      Account.Name,
      new Set<SObjectField>{ Account.Name },
      new Map<SObjectField, ScvRecordError.Type>{
        Account.Name => ScvRecordError.Type.NO_ACC_NAME
      }
    );
  }

  //

  //DTOs
  global class RequestDto {
    public Integer totalSize;
    public Boolean done;
    public List<Object> records;
  }

  @SuppressWarnings('PMD.FieldNamingConventions')
  global class ScvAccountRecordDto {
    public String Id;
    public String Name;
    public String Company_Registration_Number_c;
    public String SCV_UID_c;
  }

  global class ResponseDto {
    public String id { get; private set; }
    public String uid { get; private set; }
    public String masterCrmId { get; private set; }
    public List<ScvRecordError> recordErrors { get; private set; }

    @SuppressWarnings('PMD.ExcessiveParameterList') // required for API contract
    public ResponseDto(
      String id,
      String uid,
      String masterCrmId,
      List<ScvRecordError> recordErrors
    ) {
      this.id = id;
      this.uid = uid;
      this.masterCrmId = masterCrmId;
      this.recordErrors = recordErrors;
    }
  }
  //
}
