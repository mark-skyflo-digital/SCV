@RestResource(urlMapping='/v1/bc/scv-persons')
global with sharing class ScvPersonsV1Rest extends ScvCommonRest {
  @TestVisible
  private static Map<String, String> sourceRecordIdToParentUid = new Map<String, String>();
  public static Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>();
  public static Map<String, Decimal> sourceRecordIdToId = new Map<String, Decimal>();
  public static Map<String, Decimal> sourceRecordIdToLockVersion = new Map<String, Decimal>();

  @HttpPost
  global static void doPost() {
    String serializedResponseBody;
    ErrorResponse errorResponse;
    try {
      validateRequest();
      String raw = RestContext.request.requestBody.toString();
      ScvCommonRest.RequestDtoWb request = parseRequestWb(
        (Map<String, Object>) JSON.deserializeUntyped(raw)
      );

      //Convert request raw records into Record DTOs
      List<RecordDto> parsedRecordDtos = parseRequestRecords(request);
      ScvCommonRest.sourceRecordIdToRetryAttempts = sourceRecordIdToRetryAttempts;
      ScvCommonRest.sourceRecordIdToId = sourceRecordIdToId;
      ScvCommonRest.sourceRecordIdToLockVersion = sourceRecordIdToLockVersion;

      //Convert request Account DTOs into a canonical Account records
      List<Contact> canonicalRecords = parseContacts(parsedRecordDtos);

      //Get canonical results for the request
      ScvUidResolutionService service = new ScvUidResolutionService(
        getRecordValidator(Contact.SObjectType),
        new ScvContactMatcher(sourceRecordIdToParentUid, ScvSourceSystem.BC),
        new ScvContactSelector()
      );
      List<ScvResolutionResult> canonicalResults = service.getResolvedUids(
        canonicalRecords
      );

      //Convert canonical results to response DTO
      List<ScvCommonRest.ResponseDtoWb> results = getResultWb(canonicalResults);
      //serialize the results for the reponse
      serializedResponseBody = serializeResponse(results);
    } catch (Exception e) {
      errorResponse = handleExceptions(e); //common exception handling
    } finally {
      serializedResponseBody = (errorResponse == null
        ? serializedResponseBody
        : JSON.serialize(errorResponse));
    }
    //prepare and send response
    RestContext.response.addHeader('Content-Type', 'application/json');
    RestContext.response.responseBody = Blob.valueOf(serializedResponseBody);
  }

  //Utils
  @SuppressWarnings(
    'PMD.AvoidHardcodingId'
  ) //Justification: Appropriate in this case
  @TestVisible
  private static List<Contact> parseContacts(List<RecordDto> recordDtos) {
    List<Contact> result = new List<Contact>();
    for (RecordDto rDto : recordDtos) {
      Contact con = new Contact();
      if (rDto?.person_id != null && rDto.person_id != '') {
        con.Id = Id.valueOf('003000000000000AAA'); //placeholder Id for validation purposes
      }
      con.ContactSource__c = rDto.person_id; //Adopt a common place to temporarily store source system id (for this system, this is not a SF id)
      con.FirstName = rDto.first_name;
      con.LastName = rDto.last_name;
      con.Email = rDto.person_email;
      con.Email__c = rDto.person_email;
      con.Salutation = rDto.salutation;
      result.add(con);
    }
    return result;
  }

  @TestVisible
  private static List<RecordDto> parseRequestRecords(
    ScvCommonRest.RequestDtoWb request
  ) {
    List<RecordDto> result = new List<RecordDto>();
    for (Object recordObj : request.data) {
      if (!(recordObj instanceof Map<String, Object>)) {
        continue;
      }
      Map<String, Object> record = (Map<String, Object>) recordObj;
      //EXPLICIT MAPPING FROM JSON TO DTO
      RecordDto rDto = new RecordDto();
      rDto.person_id = String.valueOf(
        (Integer) record.get('cf_innovate_uk_person_iukbc_person_id')
      );
      rDto.last_name = (String) record.get(
        'cf_innovate_uk_person_iukbc_last_name'
      );
      rDto.first_name = (String) record.get(
        'cf_innovate_uk_person_iukbc_first_name'
      );
      rDto.person_email = (String) record.get(
        'cf_innovate_uk_person_iukbc_person_email__name'
      );
      rDto.Salutation = (String) record.get(
        'cf_innovate_uk_person_iukbc_salutation'
      );
      ///Parse Account.SCV_UID__c
      if (
        record.containsKey('cf_innovate_uk_person_scv_uid_organisation') &&
        record.get('cf_innovate_uk_person_scv_uid_organisation') != null &&
        record.get('cf_innovate_uk_person_scv_uid_organisation') != ''
      ) {
        sourceRecordIdToParentUid.put(
          rDto.person_id,
          (String) record.get('cf_innovate_uk_person_scv_uid_organisation')
        );
      }
      ///Error-handling fields
      rDto.scv_uid_resolution_attempts = Integer.valueOf(
        (Decimal) record.get(
          'cf_innovate_uk_person_scv_uid_resolution_attempts'
        )
      ) ?? 0;
      rDto.scv_uid_resolution_retry = (Boolean) record.get(
        'cf_innovate_uk_person_scv_uid_resolution_retry'
      ) ?? false;
      //workbooks id and lock fields
      rDto.wbId = Integer.valueOf((Decimal) record.get('id')) ?? 0;
      rDto.lock_version = Integer.valueOf(
        (Decimal) record.get('lock_version')
      ) ?? 0;
      result.add(rDto);
    }
    return result;
  }

  //DTOs
  ///Request
  @SuppressWarnings('PMD.FieldNamingConventions')
  global class RecordDto {
    public String person_id;
    public String first_name;
    public String last_name;
    public String person_email;
    public String salutation;
    public Map<String, String> Account;
    public Integer wbId {
      get {
        return wbId;
      }
      set {
        if (value != null) {
          wbId = value;
          sourceRecordIdToId.put(person_id, value);
        }
      }
    }
    @SuppressWarnings(
      'PMD.PropertyNamingConventions'
    ) //Justification: Mirrors incoming request structure as closely as possible
    public Integer lock_version {
      get {
        return lock_version;
      }
      set {
        if (value != null) {
          lock_version = value;
          sourceRecordIdToLockVersion.put(person_id, value);
        }
      }
    }
    public Boolean scv_uid_resolution_retry;
    @SuppressWarnings(
      'PMD.PropertyNamingConventions'
    ) //Justification: Mirrors incoming request structure as closely as possible
    public Integer scv_uid_resolution_attempts {
      get {
        return scv_uid_resolution_attempts;
      }
      set {
        if (value != null) {
          scv_uid_resolution_attempts = value;
          sourceRecordIdToRetryAttempts.put(person_id, value);
        }
      }
    }
  }
  //
}
