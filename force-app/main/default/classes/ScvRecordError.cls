@SuppressWarnings('PMD.AvoidGlobalModifier') // Component of API contract
global class ScvRecordError {
  public String errorMessage { get; private set; }
  public String errorStatusCode { get; private set; }
  public List<String> errorFields { get; private set; }
  public static final Map<Type, String> CUSTOM_ERROR_CODE_TO_MSG = new Map<Type, String>{
    Type.DUPE_ACC_NAME => 'Duplicate Account Name supplied',
    Type.NO_ACC_NAME => 'No Account Name supplied',
    Type.DUPE_COMP_NUM => 'Duplicate Company_Registration_Number__c/AccountNumber supplied',
    Type.NO_CON_NAME => 'No Contact Last Name supplied',
    Type.NO_CON_EMAIL => 'No Contact Email supplied',
    Type.DUPE_EMAIL => 'Duplicate Email supplied',
    Type.NO_CON_PARENT => 'No Contact Parent Account could be resolved'
  };

  public ScvRecordError(
    String errorMessage,
    String errorStatusCode,
    List<String> errorFields
  ) {
    this.errorMessage = errorMessage;
    this.errorStatusCode = errorStatusCode;
    this.errorFields = errorFields;
  }

  public enum Type {
    NO_ACC_NAME,
    NO_CON_NAME,
    NO_CON_EMAIL,
    NO_CON_PARENT,
    DUPE_ACC_NAME,
    DUPE_COMP_NUM,
    DUPE_EMAIL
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
        ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(customErrorCode),
        String.valueOf(customErrorCode),
        new List<String>()
      )
    };
  }

  public static List<ScvRecordError> parseErrors(
    ScvRecordError.Type customErrorCode,
    List<String> errorFields
  ) {
    return new List<ScvRecordError>{
      new ScvRecordError(
        ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(customErrorCode),
        String.valueOf(customErrorCode),
        errorFields
      )
    };
  }
}
