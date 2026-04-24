/**
 * Global external entry point servicing SCV UID resolution Contact requests from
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
                "type": "Contact",
                "url": "/services/data/v60.0/sobjects/Contact/003RR000011JRfAYAW"
            },
            "Id": "003RR000011JRfAYAW",
            "LastName": "Dill",
            "FirstName": "Stew",
            "Email1__c": "test123@gmail.com",
            "Account": {
                "attributes": {
                    "type": "Account",
                    "url": "/services/data/v60.0/sobjects/Account/001RR000011KNedYAG"
                },
                "SCV_UID__c": "IUKO-000548"
            },
            "SCV_UID_Resolution_Attempts__c": 8.0,
            "SCV_UID_Resolution_Retry__c": true
        }
    ]
}
 */
@RestResource(urlMapping='/v2/bg/scv-contacts')
global with sharing class ScvContactsV2Rest extends ScvCommonRest {
  @TestVisible
  private static Map<String, String> sourceRecordIdToParentUid = new Map<String, String>();
  public static Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>();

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
      List<Contact> canonicalRecords = parseContacts(parsedRecordDtos);

      //Get canonical results for the request
      ScvUidResolutionService service = new ScvUidResolutionService(
        getRecordValidator(Contact.SObjectType),
        new ScvContactMatcher(sourceRecordIdToParentUid, ScvSourceSystem.BG),
        new ScvContactSelector()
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
  @TestVisible
  private static List<Contact> parseContacts(List<RecordDto> recordDtos) {
    List<Contact> result = new List<Contact>();
    for (RecordDto rDto : recordDtos) {
      Contact con = new Contact();
      con.Id = rDto.Id;
      con.ContactSource__c = rDto.Id; //Adopt a common place to temporarily store source system id (for other systems, this may or mat not be a SF id)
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
  private static List<RecordDto> parseRequestRecords(
    ScvCommonRest.RequestDtoSf request
  ) {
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

  //DTOs
  ///Request
  /**
   * DTO (data transer object) class: Mirrors incoming request structure as closely
   * as possible
   */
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

  /**
   * DTO (data transer object) class: Mirrors incoming request structure as closely
   * as possible
   */
  global class SObjectAttributesDto {
    public String type;
    public String url;
  }

  //
}
