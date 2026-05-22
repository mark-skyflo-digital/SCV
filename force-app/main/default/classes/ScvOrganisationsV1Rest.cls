@RestResource(urlMapping='/v1/bc/scv-organisations')
global with sharing class ScvOrganisationsV1Rest extends ScvCommonRest {
  @TestVisible
  private static Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>();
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
      List<Account> canonicalRecords = parseRecords(parsedRecordDtos);

      //Get canonical results for the request
      ScvUidResolutionService service = new ScvUidResolutionService(
        getRecordValidator(Account.SObjectType),
        new ScvAccountMatcher(ScvSourceSystem.BC),
        new ScvAccountSelector()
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
  private static List<Account> parseRecords(List<RecordDto> recordDtos) {
    List<Account> result = new List<Account>();
    for (RecordDto rDto : recordDtos) {
      Account acc = new Account();
      if (rDto?.organisation_id != null && rDto.organisation_id != '') {
        acc.Id = Id.valueOf('001000000000000AAA'); //placeholder Id for validation purposes
      }
      acc.AccountSource__c = rDto.organisation_id; //Adopt a common place to temporarily store source system id (for this system, this is not a SF id)
      acc.Name = rDto.organisation_name;
      acc.AccountNumber = rDto.organisation_reg_no;
      result.add(acc);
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
      //TODO - could optionally map straight into canonical record (Account.SObject)
      RecordDto rDto = new RecordDto();
      rDto.organisation_id = String.valueOf(
        (Integer) record.get(
          'cf_innovate_uk_organisation_iukbc_organisation_id'
        )
      );
      rDto.organisation_name = (String) record.get(
        'cf_innovate_uk_organisation_iukbc_organisation_name__name'
      );
      rDto.organisation_reg_no = (String) record.get(
        'cf_innovate_uk_organisation_iukbc_organisation_reg_no'
      );
      //Error handling fields
      rDto.scv_uid_resolution_attempts = Integer.valueOf(
        (Decimal) record.get('cf_innovate_uk_scv_uid_resolution_attempts')
      ) ?? 0;
      rDto.scv_uid_resolution_retry = (Boolean) record.get(
        'cf_innovate_uk_scv_uid_resolution_retry'
      ) ?? false;
      rDto.wbId = Integer.valueOf((Decimal) record.get('id')) ?? 0;
      rDto.lock_version = Integer.valueOf(
        (Decimal) record.get('lock_version')
      ) ?? 0;
      result.add(rDto);
    }

    return result;
  }

  //

  //DTOs
  @SuppressWarnings(
    'PMD.FieldNamingConventions'
  ) //Justification: Mirrors incoming request structure as closely as possible
  global class RecordDto {
    public String organisation_id;
    public String organisation_name;
    public String organisation_reg_no;
    public Boolean scv_uid_resolution_retry;
    public Integer wbId {
      get {
        return wbId;
      }
      set {
        if (value != null) {
          wbId = value;
          sourceRecordIdToId.put(organisation_id, value);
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
          sourceRecordIdToLockVersion.put(organisation_id, value);
        }
      }
    }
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
          sourceRecordIdToRetryAttempts.put(organisation_id, value);
        }
      }
    }
  }
  //
}
