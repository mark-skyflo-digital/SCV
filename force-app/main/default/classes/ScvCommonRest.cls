@SuppressWarnings('PMD.AvoidGlobalModifier') //Justification: API contract
global abstract class ScvCommonRest {
  private static final Integer MIN_BODY_SIZE = 59;
  @TestVisible
  private static final String EMPTY_REQUEST_BODY_ERR_MSG = 'Request body is empty';
  @TestVisible
  private static final String INVALID_REQUEST_BODY_ERR_MSG = 'Invalid request body';
  public static final String GENERIC_ERR_MSG = 'A general error has occurred, see logs for full details: ';
  public static Map<String, Decimal> sourceRecordIdToRetryAttempts = new Map<String, Decimal>();

  public static void validateRequest() {
    System.debug(
      '%%%  RestContext.request.requestBody.toString():' +
      RestContext.request.requestBody.toString()
    );
    System.debug(
      '%%%  RestContext.request.requestBody.length():' +
      RestContext.request.requestBody.toString().length()
    );
    System.RestRequest request = RestContext.request;
    ErrorResponse errorResponse;
    Integer requestLength = request?.requestBody?.toString()?.length() ?? 0;
    if (request?.requestBody == null || requestLength == 0) {
      throw new ScvRestException(EMPTY_REQUEST_BODY_ERR_MSG);
    } else if (request.requestBody.toString().length() < MIN_BODY_SIZE) {
      throw new ScvRestException(INVALID_REQUEST_BODY_ERR_MSG);
    }
  }

  public static void debugException(Exception e) {
    System.debug(LoggingLevel.ERROR, e.getTypeName());
    System.debug(LoggingLevel.ERROR, e.getMessage());
    System.debug(LoggingLevel.ERROR, e.getStackTraceString());
  }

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

  public static List<ScvCommonRest.ResponseDto> getResult(
    List<ScvResolutionResult> canonicalResults
  ) {
    System.debug(
      'XXX sourceRecordIdToRetryAttempts: ' + sourceRecordIdToRetryAttempts
    );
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
      System.debug('ResponseDto: ' + response);
    }
    return result;
  }

  public static String serializeResponse(List<ResponseDto> results) {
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
      System.debug(LoggingLevel.ERROR, dmlException);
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

  public static ScvRecordValidator getRecordValidator(SObjectType sobjectType) {
    ScvRecordValidator result;
    String sobjectTypeName = String.valueOf(sobjectType);
    switch on sobjectTypeName {
      when 'Contact' {
        result = new ScvGenericValidator(
          Contact.SObjectType,
          Contact.Email__c,
          new Set<SObjectField>{ Contact.LastName, Contact.Email__c },
          new Map<SObjectField, ScvRecordError.Type>{
            Contact.Email__c => ScvRecordError.Type.NO_CON_EMAIL,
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

  public class ErrorResponse {
    public string message;
    public string errorCode;

    public ErrorResponse(string message, string errorCode) {
      this.message = message;
      this.errorCode = errorCode;
    }
  }

  public class ScvRestException extends Exception {
  }

  global class RequestDtoSf {
    public Integer totalSize;
    public Boolean done;
    public List<Object> records;
  }

  global class RequestDtoWb {
    public Integer total;
    public Boolean success;
    public List<Object> data;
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
}
