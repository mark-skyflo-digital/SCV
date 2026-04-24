/**
 * Provides recordf error structure and handling
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
@SuppressWarnings('PMD.AvoidGlobalModifier') // Component of API contract
global class ScvRecordError {
  public enum Type {
    NO_ACC_NAME,
    NO_CON_NAME,
    NO_CON_EMAIL,
    NO_CON_PARENT,
    DUPE_ACC_NAME,
    DUPE_COMP_NUM,
    DUPE_EMAIL,
    REC_VAL_MULTI,
    REC_GEN_ERROR
  }
  /**
   * The error message
   */
  public String errorMessage { get; private set; }
  /**
   * The error status code
   */
  public String errorStatusCode { get; private set; }
  /**
   * The field(s) related to the error
   */
  public List<String> errorFields { get; private set; }
  /**
   * Map from error type to the appropriate error message
   */
  public static Map<Type, String> customErrorCodeToMsg {
    get {
      if (customErrorCodeToMsg == null) {
        customErrorCodeToMsg = new Map<Type, String>{
          Type.DUPE_ACC_NAME => 'Duplicate Account Name supplied',
          Type.NO_ACC_NAME => 'Mandatory field missing',
          Type.DUPE_COMP_NUM => 'Duplicate Company_Registration_Number__c/AccountNumber supplied',
          Type.NO_CON_NAME => 'Mandatory field missing',
          Type.NO_CON_EMAIL => 'Mandatory field missing',
          Type.DUPE_EMAIL => 'Duplicate Email1__c supplied',
          Type.NO_CON_PARENT => 'No Contact Parent Account could be resolved',
          Type.REC_VAL_MULTI => 'Multiple required record fields missing',
          Type.REC_GEN_ERROR => 'General record validation error, see error fields for details of missing required fields'
        };
      }
      return customErrorCodeToMsg;
    }
    set;
  }

  /**
   * Creates a new record error object
   * @param errorMessage The error message
   * @param errorStatusCode The error status code
   * @param errorFields The field(s) related to the error
   */
  public ScvRecordError(
    String errorMessage,
    String errorStatusCode,
    List<String> errorFields
  ) {
    this.errorMessage = errorMessage;
    this.errorStatusCode = errorStatusCode;
    this.errorFields = errorFields;
  }

  //ERROR PARSING
  /**
   * Converts database errors to this common error format
   * @param errors List of Database errors to parse
   * @return List of common error object(s)
   */
  public static List<ScvRecordError> parseErrors(List<Database.Error> errors) {
    List<ScvRecordError> parsedErrors = new List<ScvRecordError>();
    for (Database.Error error : errors) {
      parsedErrors.add(
        new ScvRecordError(
          error.getMessage(),
          String.valueOf(error.getStatusCode()),
          error.getFields()
        )
      );
    }
    return parsedErrors;
  }

  /**
   * Creates common error object using just an error type
   * @param customErrorCode Error type
   * @return List of common error object(s)
   */
  public static List<ScvRecordError> parseErrors(
    ScvRecordError.Type customErrorCode
  ) {
    return new List<ScvRecordError>{
      new ScvRecordError(
        customErrorCodeToMsg.get(customErrorCode),
        String.valueOf(customErrorCode),
        new List<String>()
      )
    };
  }

  /**
   * Creates common error object using an error type
   * @param customErrorCode Error type
   * @param errorFields List of error fields as strings
   * @return List of common error object(s)
   */
  public static List<ScvRecordError> parseErrors(
    ScvRecordError.Type customErrorCode,
    List<String> errorFields
  ) {
    String errorMessage = customErrorCodeToMsg?.get(customErrorCode) != null
      ? customErrorCodeToMsg?.get(customErrorCode)
      : 'Unknown error';
    return new List<ScvRecordError>{
      new ScvRecordError(
        errorMessage,
        String.valueOf(customErrorCode),
        errorFields
      )
    };
  }

  /**
   * Creates common error object using an error type
   * @param customErrorCode Error type
   * @param errorFields List of error fields as SObjectField
   * @return List of common error object(s)
   */
  public static List<ScvRecordError> parseErrors(
    ScvRecordError.Type customErrorCode,
    List<SObjectField> errorFields
  ) {
    List<String> errorFieldsStr = new List<String>();
    for (SObjectField field : errorFields) {
      errorFieldsStr.add(field.toString());
    }
    return new List<ScvRecordError>{
      new ScvRecordError(
        customErrorCodeToMsg.get(customErrorCode),
        String.valueOf(customErrorCode),
        errorFieldsStr
      )
    };
  }

  /**
   * Improves debug output of this object
   * @return Formatted object string representation
   */
  public override String toString() {
    return 'ErrorCode=' +
      this.errorStatusCode +
      ', ErrorMessage=' +
      this.errorMessage +
      ', ErrorFields=' +
      this.errorFields;
  }
}
