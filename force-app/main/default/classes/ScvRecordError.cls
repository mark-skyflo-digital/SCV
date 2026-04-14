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

  public String errorMessage { get; private set; }
  public String errorStatusCode { get; private set; }
  public List<String> errorFields { get; private set; }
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
  @TestVisible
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

  public static List<ScvRecordError> parseErrors(
    ScvRecordError.Type customErrorCode,
    List<String> errorFields
  ) {
    System.debug('customErrorCode: ' + customErrorCode);
    String errorMessage = customErrorCodeToMsg?.get(customErrorCode);
    System.debug('errorMessage: ' + errorMessage);
    if (errorMessage == null) {
      errorMessage = 'Unknown error';
    }
    return new List<ScvRecordError>{
      new ScvRecordError(
        errorMessage,
        String.valueOf(customErrorCode),
        errorFields
      )
    };
  }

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
  public override String toString() {
    return 'ErrorCode=' +
      this.errorStatusCode +
      ', ErrorMessage=' +
      this.errorMessage +
      ', ErrorFields=' +
      this.errorFields;
  }
}
