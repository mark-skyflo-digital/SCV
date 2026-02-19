@RestResource(urlMapping='/v1/bg/scv-contacts-dev')
global with sharing class ScvContactsDev {
  private static Map<String, String> sourceRecordIdToParentUid = new Map<String, String>();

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
        new ScvContactValidator(),
        new ScvContactMatcher(sourceRecordIdToParentUid)
      )
      .getResolvedUids_dev(parsedCanonicalRecords);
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

  //TEMP - mock response
  /*
  private static List<ResponseDto> getMockResult(RequestDto request) {
    List<ResponseDto> results = new List<ResponseDto>();
    for (RecordDto rDto : request.records) {
      results.add(
        new ResponseDto(
          rDto.Id,
          '[MOCK UID]',
          '[MOCK masterCrmId]',
          new List<ScvRecordError>()
        )
      );
    }

    return results;
  }*/

  //Utils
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

  /*
    private static List<ResponseDto> getResult(List<ScvUidResolutionService.ResolutionResult> canonicalResults){
        List<ResponseDto> result = new List<ResponseDto>();
        for(ScvUidResolutionService.ResolutionResult canonicalResult : canonicalResults){
            result.add(new ResponseDto(canonicalResult.Id, canonicalResult.resolvedRecordUid, canonicalResult.recordErrors));
        }
        return result;
    }*/

  private static List<Contact> parseContacts(List<RecordDto> recordDtos) {
    List<Contact> result = new List<Contact>();
    //System.debug('recordDtos: ' + recordDtos);
    for (RecordDto rDto : recordDtos) {
      Contact con = new Contact();
      con.Id = rDto.Id;
      con.FirstName = rDto.FirstName;
      con.LastName = rDto.LastName;
      con.Email = rDto.Email;
      result.add(con);
    }
    return result;
  }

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
      rDto.LastName = (String) record.get('LastName');
      rDto.Email = (String) record.get('Email');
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

      result.add(rDto);
    }
    return result;
  }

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
  //

  //DTOs
  global class RequestDto {
    public Integer totalSize;
    public Boolean done;
    public List<Object> records;
  }

  @SuppressWarnings('PMD.FieldNamingConventions') // Fields must match JSON keys
  global class RecordDto {
    public SObjectAttributesDto attributes;
    public String Id; // match JSON key "Id"
    public String FirstName; // match JSON key "FirstName"
    public String LastName; // match JSON key "LastName"
    public String Email; // match JSON key "Email"
    public Map<String, String> Account;
  }

  global class SObjectAttributesDto {
    public String type;
    public String url;
  }

  global class ResponseDto {
    String id { get; private set; }
    String uid { get; private set; }
    String masterCrmId { get; private set; }
    List<ScvRecordError> recordErrors { get; private set; }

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
