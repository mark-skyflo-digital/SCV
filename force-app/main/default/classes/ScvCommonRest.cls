/**
 * Common handling for REST classes to facilitate re-use
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
@SuppressWarnings('PMD.AvoidGlobalModifier') //Justification: API contract
global abstract class ScvCommonRest {
  private static final Integer MIN_BODY_SIZE = 59;
  @TestVisible
  private static final String EMPTY_REQUEST_BODY_ERR_MSG = 'Request body is empty';
  @TestVisible
  private static final String INVALID_REQUEST_BODY_ERR_MSG = 'Invalid request body';
  public static final String GENERIC_ERR_MSG = 'A general error has occurred, see logs for full details: ';
  public static Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>();
  public static Map<String, Decimal> sourceRecordIdToId = new Map<String, Decimal>();
  public static Map<String, Decimal> sourceRecordIdToLockVersion = new Map<String, Decimal>();

  /**
   * Simple checks to enforce valid requests
   * @exception
   */
  public static void validateRequest() {
    System.RestRequest request = RestContext.request;
    Integer requestLength = request?.requestBody?.toString()?.length() ?? 0;
    if (request?.requestBody == null || requestLength == 0) {
      throw new ScvRestException(EMPTY_REQUEST_BODY_ERR_MSG);
    } else if (request.requestBody.toString().length() < MIN_BODY_SIZE) {
      throw new ScvRestException(INVALID_REQUEST_BODY_ERR_MSG);
    }
  }

  /**
   * Helper method that standardises logging output in exception handling
   * @param e Exception encountered
   */
  @SuppressWarnings('PMD.AvoidDebugStatements') //Justification: Error debug
  public static void debugException(Exception e) {
    System.debug(LoggingLevel.ERROR, e.getTypeName());
    System.debug(LoggingLevel.ERROR, e.getMessage());
    System.debug(LoggingLevel.ERROR, e.getStackTraceString());
  }

  /**
   * Parses an object wrapper map into a request DTO specific to the source system
   * @param wrapper the object wrapper map
   * @return Request DTO for Salesforce source systems
   */
  public static RequestDtoSf parseRequestSf(Map<String, Object> wrapper) {
    RequestDtoSf request = new RequestDtoSf();
    request.totalSize = (Integer) wrapper.get('totalSize');
    request.done = (Boolean) wrapper.get('done');
    request.records = (List<Object>) wrapper.get('records');
    if (request.records == null) {
      request.records = new List<Object>();
    }
    return request;
  }

  /**
   * Parses an object wrapper map into a request DTO specific to the source system
   * @param wrapper the object wrapper map
   * @return Request DTO for Workbooks source systems
   */
  public static RequestDtoWb parseRequestWb(Map<String, Object> wrapper) {
    RequestDtoWb request = new RequestDtoWb();
    request.total = (Integer) wrapper.get('total');
    request.success = (Boolean) wrapper.get('success');
    request.data = (List<Object>) wrapper.get('data');
    if (request.data == null) {
      request.data = new List<Object>();
    }
    return request;
  }

  /**
   * Accepts canonical results and converts into response DTOs, increments
   * resolution attempts for the specific record
   * @param canonicalResults UID resolution results
   * @return Response DTOs
   */
  public static List<ScvCommonRest.ResponseDto> getResult(
    List<ScvResolutionResult> canonicalResults
  ) {
    List<ResponseDto> result = new List<ResponseDto>();
    for (ScvResolutionResult canonicalResult : canonicalResults) {
      ResponseDto response = new ResponseDto(
        canonicalResult.Id,
        canonicalResult.resolvedRecordUid,
        (sourceRecordIdToRetryAttempts.get(canonicalResult.Id) ?? 0.0) +
        1.0, //increment attempts
        canonicalResult.masterCrmId,
        canonicalResult.recordErrors
      );
      result.add(response);
    }
    return result;
  }

  /**
   * Accepts canonical results and converts into workbooks response DTOs, increments
   * resolution attempts for the specific record
   * @param canonicalResults UID resolution results
   * @return Response DTOs
   */
  public static List<ScvCommonRest.ResponseDtoWb> getResultWb(
    List<ScvResolutionResult> canonicalResults
  ) {
    List<ResponseDtoWb> result = new List<ResponseDtoWb>();
    for (ScvResolutionResult canonicalResult : canonicalResults) {
      ResponseDtoWb response = new ResponseDtoWb(
        canonicalResult.Id,
        canonicalResult.resolvedRecordUid,
        (sourceRecordIdToRetryAttempts.get(canonicalResult.Id) ?? 0.0) +
        1.0, //increment attempts
        canonicalResult.masterCrmId,
        sourceRecordIdToId.get(canonicalResult.Id) ??
          0.0, //TODO
        sourceRecordIdToLockVersion.get(canonicalResult.Id) ??
          0.0, //TODO
        canonicalResult.recordErrors
      );
      result.add(response);
    }
    return result;
  }

  /**
   * Prepares the serialized response for a request
   * @param responseDtoResults response DTOs
   * @return  The serialized response
   */
  public static String serializeResponse(List<ResponseDto> responseDtoResults) {
    JSONGenerator gen = JSON.createGenerator(true);
    gen.writeStartArray();

    for (ResponseDto rDto : responseDtoResults) {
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

  /**
   * Prepares the serialized response for a request
   * @param responseDtoResults workbooks response DTOs
   * @return  The serialized response
   */
  public static String serializeResponse(
    List<ResponseDtoWb> responseDtoResults
  ) {
    JSONGenerator gen = JSON.createGenerator(true);
    gen.writeStartArray();

    for (ResponseDtoWb rDto : responseDtoResults) {
      gen.writeStartObject();
      gen.writeStringField('recordId', rDto?.id ?? '');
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
      gen.writeNumberField('id', rDto?.wbId ?? 0.0);
      gen.writeNumberField('lock_version', rDto?.lockVersion ?? 0.0);
      gen.writeFieldName('recordErrors');
      gen.writeObject(rDto?.recordErrors);
      gen.writeEndObject();
    }
    gen.writeEndArray();

    return gen.getAsString();
  }

  /**
   * Common exception handling to convert exceptions to error responses, set
   * response status code
   * @param e The encountered exception
   * @return  The parsed ErrorResponse for an exception
   */
  @SuppressWarnings('PMD.AvoidDebugStatements') //Justification: Error debug
  public static ErrorResponse handleExceptions(Exception e) {
    ErrorResponse errorResponse;
    Integer statusCode;
    try {
      if (e != null) {
        throw e;
      }
    } catch (ScvCommonRest.ScvRestException scvException) {
      debugException(scvException);
      errorResponse = new ErrorResponse(
        scvException.getMessage(),
        scvException.getTypeName()
      );
      statusCode = 400;
    } catch (DmlException dmlException) {
      debugException(dmlException);
      System.debug(LoggingLevel.ERROR, dmlException); //Additional debug statement to surface DMLException specifics
      errorResponse = new ErrorResponse(
        dmlException.getNumDml() + ' DML errors occurred.',
        dmlException.getTypeName()
      );
      statusCode = 500;
    } catch (Exception ex) {
      debugException(ex);
      errorResponse = new ErrorResponse(ex.getMessage(), ex.getTypeName());
      statusCode = 500;
    } finally {
      RestContext.response.statusCode = statusCode;
    }
    return errorResponse;
  }

  /**
   * Provides a generic validator setup appropriately for the SObjectType being handled, sets
   * critical values like `recordIdentifierField`, `mandatoryFields`, `fieldToErrorType` for
   * correct validator operation
   * @param sobjectType the SObjectType being handled
   * @return  The validator setup for a given SObjectType
   */
  public static ScvRecordValidator getRecordValidator(SObjectType sobjectType) {
    ScvRecordValidator result;
    String sobjectTypeName = String.valueOf(sobjectType);
    switch on sobjectTypeName {
      when 'Contact' {
        result = new ScvGenericValidator(
          Contact.SObjectType,
          Contact.Email,
          new Set<SObjectField>{ Contact.LastName, Contact.Email },
          new Map<SObjectField, ScvRecordError.Type>{
            Contact.Email => ScvRecordError.Type.NO_CON_EMAIL,
            Contact.LastName => ScvRecordError.Type.NO_CON_NAME
          }
        );
      }
      when 'Account' {
        result = new ScvGenericValidator(
          Account.SObjectType,
          Account.Name,
          new Set<SObjectField>{ Account.Name },
          new Map<SObjectField, ScvRecordError.Type>{
            Account.Name => ScvRecordError.Type.NO_ACC_NAME
          }
        );
      }
    }
    return result;
  }

  //Sub-classes
  /**
   * Common error response format - (need to be able to create for custom errors, hence custom subclass)
   */
  public class ErrorResponse {
    public string message;
    public string errorCode;

    /**
     * Creates an ErrorResponse
     * @param message the error message
     * @param errorCode the error code, E.g., 'REQUIRED_FIELD_MISSING'
     */
    public ErrorResponse(string message, string errorCode) {
      this.message = message;
      this.errorCode = errorCode;
    }
  }

  /**
   * Common SCV exception
   */
  public class ScvRestException extends Exception {
  }

  /**
   * DTO for Salesforce-sourced requests
   */
  global class RequestDtoSf {
    public Integer totalSize;
    public Boolean done;
    public List<Object> records;
  }

  /**
   * DTO for Workbooks-sourced requests
   */
  global class RequestDtoWb {
    public Integer total;
    public Boolean success;
    public List<Object> data;
  }

  ///Response
  /**
   * Common response DTO (data transfer object)
   */
  global class ResponseDto {
    /**
     * Source system record Id (Salesforce or Workbooks Id)
     */
    public String id { get; private set; }
    /**
     * The resolved SCV UID for this record (if resolved, else blank)
     */
    public String uid { get; private set; }
    public Boolean retryFlag = false;
    /**
     * The UID resolution attempt counter (request value +1)
     */
    public Decimal attemptCounter { get; private set; }
    /**
     * The master CRM record Id that this request record matched to or created (if no-match) (if resolved, else blank)
     */
    public String masterCrmId { get; private set; }
    /**
     * Any errors encountered for this record during UID resolution
     */
    public List<ScvRecordError> recordErrors { get; private set; }

    /**
     * Creates a response DTO
     * @param id Source system record Id
     * @param uid The resolved SCV UID for this record (if resolved, else blank)
     * @param attemptCounter The UID resolution attempt counter (request value +1)
     * @param masterCrmId The master CRM record Id that this request record matched to or created (if no-match) (if resolved, else blank)
     * @param recordErrors Any errors encountered for this record during UID resolution
     */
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
  /**
   * Workbooks response DTO (data transfer object)
   */
  global class ResponseDtoWb {
    /**
     * Source system record Id (Workbooks Id)
     */
    public String id { get; private set; }
    /**
     * The resolved SCV UID for this record (if resolved, else blank)
     */
    public String uid { get; private set; }
    public Boolean retryFlag = false;
    /**
     * The UID resolution attempt counter (request value +1)
     */
    public Decimal attemptCounter { get; private set; }
    /**
     * The master CRM record Id that this request record matched to or created (if no-match) (if resolved, else blank)
     */
    public String masterCrmId { get; private set; }
    public Decimal wbId { get; private set; }
    public Decimal lockVersion { get; private set; }
    /**
     * Any errors encountered for this record during UID resolution
     */
    public List<ScvRecordError> recordErrors { get; private set; }

    /**
     * Creates a response DTO for the Workbooks source system
     * @param id Workbooks record Id
     * @param uid The resolved SCV UID for this record (if resolved, else blank)
     * @param attemptCounter The UID resolution attempt counter (request value +1)
     * @param masterCrmId The master CRM record Id that this request record matched to or created (if no-match) (if resolved, else blank)
     * @param wbId echo back of the request 'id'
     * @param lockVersion echo back of the request 'lock_version'
     * @param recordErrors Any errors encountered for this record during UID resolution
     */
    @SuppressWarnings('PMD.ExcessiveParameterList') //Required in this case
    public ResponseDtoWb(
      String id,
      String uid,
      Decimal attemptCounter,
      String masterCrmId,
      Decimal wbId,
      Decimal lockVersion,
      List<ScvRecordError> recordErrors
    ) {
      this.id = id;
      this.uid = uid;
      this.attemptCounter = attemptCounter;
      this.masterCrmId = masterCrmId;
      this.wbId = wbId;
      this.lockVersion = lockVersion;
      this.recordErrors = recordErrors;
    }
  }
}
