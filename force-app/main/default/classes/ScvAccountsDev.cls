@RestResource(urlMapping='/v1/bg/scv-accounts-dev')
global with sharing class ScvAccountsDev {
  @TestVisible
  private static Map<Id, Decimal> sourceRecordIdToRetryAttempts = new Map<Id, Decimal>();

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
    List<RecordDto> parsedAccDtos = parseRequestRecords(request);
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
      gen.writeBooleanField(
        'SCV_UID_Resolution_Retry__c',
        rDto?.retryFlag ?? false
      );
      gen.writeNumberField(
        'SCV_UID_Resolution_Attempts__c',
        rDto?.attemptCounter ?? 1.0
      );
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
          (sourceRecordIdToRetryAttempts.get(canonicalResult.Id) ?? 0.0) +
          1.0, //increment attempts
          canonicalResult.masterCrmId,
          canonicalResult.recordErrors
        )
      );
    }
    return result;
  }

  @TestVisible
  private static List<Account> parseAccounts(List<RecordDto> recordDtos) {
    List<Account> result = new List<Account>();
    //System.debug('recordDtos: ' + recordDtos);
    for (RecordDto rDto : recordDtos) {
      Account acc = new Account();
      acc.Id = rDto.Id;
      acc.Name = rDto.Name;
      acc.AccountNumber = rDto.Company_Registration_Number_c;
      result.add(acc);
    }
    return result;
  }

  @TestVisible
  private static List<RecordDto> parseRequestRecords(RequestDto request) {
    List<RecordDto> result = new List<RecordDto>();
    for (Object recordObj : request.records) {
      if (!(recordObj instanceof Map<String, Object>)) {
        continue;
      }
      Map<String, Object> record = (Map<String, Object>) recordObj;
      //EXPLICIT MAPPING FROM JSON TO DTO
      //TODO - could optionally map straight into canonical record (Account.SObject)
      RecordDto rDto = new RecordDto();
      rDto.Id = (String) record.get('Id');
      rDto.Name = (String) record.get('Name');
      rDto.Company_Registration_Number_c = (String) record.get(
        'Company_Registration_Number__c'
      );
      //Error handling fields
      rDto.SCV_UID_Resolution_Attempts_c = Integer.valueOf(
        (Decimal) record.get('SCV_UID_Resolution_Attempts__c')
      ) ?? 0;
      rDto.SCV_UID_Resolution_Retry_c = (Boolean) record.get(
        'SCV_UID_Resolution_Retry__c'
      ) ?? false;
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
  ///Request
  global class RequestDto {
    public Integer totalSize;
    public Boolean done;
    public List<Object> records;
  }

  @SuppressWarnings('PMD.FieldNamingConventions')
  global class RecordDto {
    public String Id;
    public String Name;
    public String Company_Registration_Number_c;
    public String SCV_UID_c;
    public Boolean SCV_UID_Resolution_Retry_c;
    public Integer SCV_UID_Resolution_Attempts_c {
      get {
        return SCV_UID_Resolution_Attempts_c;
      }
      set {
        if (value != null) {
          SCV_UID_Resolution_Attempts_c = value;
          sourceRecordIdToRetryAttempts.put(Id, value);
        }
      }
    }
  }

  ///Response
  global class ResponseDto {
    public String id { get; private set; }
    public String uid { get; private set; }
    public Boolean retryFlag = false;
    public Decimal attemptCounter { get; private set; }
    public String masterCrmId { get; private set; }
    public List<ScvRecordError> recordErrors { get; private set; }

    @SuppressWarnings('PMD.ExcessiveParameterList') // required for API contract
    public ResponseDto(
      String id,
      String uid,
      Decimal attemptCounter,
      String masterCrmId,
      List<ScvRecordError> recordErrors
    ) {
      this.id = id;
      this.uid = uid;
      this.attemptCounter = attemptCounter;
      this.masterCrmId = masterCrmId;
      this.recordErrors = recordErrors;
    }
  }
  //
}
