@RestResource(urlMapping='/v1/bg/scv-contacts-dev')
global with sharing class ScvContactsDev {
  @TestVisible
  private static Map<String, String> sourceRecordIdToParentUid = new Map<String, String>();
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

    //Convert request raw records into Record DTOs
    List<RecordDto> parsedRecordDtos = parseRequestRecords(request);
    System.debug('parsedRecordDtos: ' + parsedRecordDtos);

    //Convert Account DTOs into a canonical Account records
    List<Contact> parsedCanonicalRecords = parseContacts(parsedRecordDtos);
    System.debug('parsedCanonicalRecords: ' + parsedCanonicalRecords);

    List<ScvResolutionResult> canonicalResults = new ScvUidResolutionService(
        getScvRecordValidator(),
        new ScvContactMatcher(sourceRecordIdToParentUid),
        new ScvContactSelector()
      )
      .getResolvedUids(parsedCanonicalRecords);
    System.debug('canonicalResults: ' + canonicalResults);
    //List<ResponseDto> results = getMockResult(request);

    //Convert canonical results to response DTO
    List<ResponseDto> results = getResult(canonicalResults);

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
  private static List<Contact> parseContacts(List<RecordDto> recordDtos) {
    List<Contact> result = new List<Contact>();
    //System.debug('recordDtos: ' + recordDtos);
    for (RecordDto rDto : recordDtos) {
      Contact con = new Contact();
      con.Id = rDto.Id;
      con.FirstName = rDto.FirstName;
      con.LastName = rDto.LastName;
      con.Email = rDto.Email1_c;
      con.Email__c = rDto.Email1_c;
      con.Salutation = rDto.Salutation;
      result.add(con);
    }
    return result;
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
  private static List<RecordDto> parseRequestRecords(RequestDto request) {
    List<RecordDto> result = new List<RecordDto>();
    for (Object recordObj : request.records) {
      if (!(recordObj instanceof Map<String, Object>)) {
        continue;
      }
      Map<String, Object> record = (Map<String, Object>) recordObj;
      //EXPLICIT MAPPING FROM JSON TO DTO
      RecordDto rDto = new RecordDto();
      rDto.Id = (String) record.get('Id');
      rDto.LastName = (String) record.get('LastName');
      rDto.FirstName = (String) record.get('FirstName');
      rDto.Email1_c = (String) record.get('Email1__c');
      rDto.Salutation = (String) record.get('Salutation');
      ///Parse Account.SCV_UID__c
      if (record.containsKey('Account')) {
        Map<String, Object> accRecord = (Map<String, Object>) record.get(
          'Account'
        );
        if (accRecord != null && accRecord.containsKey('SCV_UID__c')) {
          sourceRecordIdToParentUid.put(
            rDto.Id,
            (String) accRecord.get('SCV_UID__c')
          );
        }
      }
      ///Error-handling fields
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
      Contact.SObjectType,
      Contact.Email__c,
      new Set<SObjectField>{ Contact.LastName, Contact.Email__c },
      new Map<SObjectField, ScvRecordError.Type>{
        Contact.Email__c => ScvRecordError.Type.NO_CON_EMAIL,
        Contact.LastName => ScvRecordError.Type.NO_CON_NAME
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
    public SObjectAttributesDto attributes;
    public String Id;
    public String FirstName;
    public String LastName;
    public String Email1_c;
    public String Salutation;
    public Map<String, String> Account;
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

  global class SObjectAttributesDto {
    public String type;
    public String url;
  }

  ///Response
  global class ResponseDto {
    public String id { get; private set; }
    public String uid { get; private set; }
    public Boolean retryFlag = false;
    public Decimal attemptCounter { get; private set; }
    public String masterCrmId { get; private set; }
    public List<ScvRecordError> recordErrors { get; private set; }

    @SuppressWarnings('PMD.ExcessiveParameterList') //Required in this case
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
