/**
 * Global external entry point servicing SCV UID resolution Account requests from
 * BG source system. It runs with sharing, so depends on a running user with the
 * correct SCV permissions.
 * @author Paul Bircham (SCV)
 * @since v1.0
 * @example
 * {
    "totalSize": 1,
    "done": true,
    "records": [
        {
            "attributes": {
                "type": "Account",
                "url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"
            },
            "Id": "001RR000011KNedYAG",
            "Name": "Defiant Corp. 23041059",
            "SCV_UID_Resolution_Attempts__c": null,
            "SCV_UID_Resolution_Retry__c": false
        }
    ]
}
 */
@RestResource(urlMapping='/v2/bg/scv-accounts')
global with sharing class ScvAccountsV2Rest extends ScvCommonRest {
  @TestVisible
  private static Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>();

  /**
   * Global external entry point: POST
   */
  @HttpPost
  global static void doPost() {
    String serializedResponseBody;
    ErrorResponse errorResponse;
    try {
      validateRequest();

      String raw = RestContext.request.requestBody.toString();
      ScvCommonRest.RequestDtoSf request = parseRequestSf(
        (Map<String, Object>) JSON.deserializeUntyped(raw)
      );

      //Convert request raw records into Record DTOs
      List<RecordDto> parsedRecordDtos = parseRequestRecords(request);
      ScvCommonRest.sourceRecordIdToRetryAttempts = sourceRecordIdToRetryAttempts;

      //Convert request Account DTOs into a canonical Account records
      List<Account> canonicalRecords = parseRecords(parsedRecordDtos);

      //Get canonical results for the request
      ScvUidResolutionService service = new ScvUidResolutionService(
        getRecordValidator(Account.SObjectType),
        new ScvAccountMatcher(ScvSourceSystem.BG),
        new ScvAccountSelector()
      );
      List<ScvResolutionResult> canonicalResults = service.getResolvedUids(
        canonicalRecords
      );

      //Convert canonical results to response DTO
      List<ScvCommonRest.ResponseDto> results = getResult(canonicalResults);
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
  /**
   * Utility method:
   * @param recordDtos
   * @return  `List<Account>`
   */
  @TestVisible
  private static List<Account> parseRecords(List<RecordDto> recordDtos) {
    List<Account> result = new List<Account>();
    for (RecordDto rDto : recordDtos) {
      Account acc = new Account();
      acc.Id = rDto.Id;
      acc.AccountSource__c = rDto.Id; //Adopt a common place to temporarily store source system id (for other systems, this may or mat not be a SF id)
      acc.Name = rDto.Name;
      acc.AccountNumber = rDto.Company_Registration_Number_c;
      result.add(acc);
    }
    return result;
  }

  /**
   * Utility method: Parses the incoming request into record DTOs
   * @param request The received request
   * @return Parsed record DTOs
   */
  @TestVisible
  private static List<RecordDto> parseRequestRecords(RequestDtoSf request) {
    List<RecordDto> result = new List<RecordDto>();
    for (Object recordObj : request.records) {
      if (!(recordObj instanceof Map<String, Object>)) {
        continue;
      }
      Map<String, Object> record = (Map<String, Object>) recordObj;
      //EXPLICIT MAPPING FROM JSON TO DTO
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
  //

  //DTOs
  /**
   * DTO (data transer object) class: Mirrors incoming request structure as closely
   * as possible
   */
  @SuppressWarnings(
    'PMD.FieldNamingConventions'
  ) //Justification: Mirrors incoming request structure as closely as possible
  global class RecordDto {
    public String Id;
    public String Name;
    public String Company_Registration_Number_c;
    public String SCV_UID_c;
    public Boolean SCV_UID_Resolution_Retry_c;
    /**
     * Property for the number of resolution attempts made for a given record
     */
    @SuppressWarnings(
      'PMD.PropertyNamingConventions'
    ) //Justification: Mirrors incoming request structure as closely as possible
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
  //
}
