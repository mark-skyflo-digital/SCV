public with sharing class ScvContactValidatorV1 implements ScvRecordValidator {
  private static final SObjectField RECORD_IDENTIFIER_FIELD = Contact.Email__c;
  private static final Set<SObjectField> MANDATORY_FIELDS = new Set<SObjectField>{
    Contact.LastName
  };
  private static final Map<SObjectField, ScvRecordError.Type> FIELD_TO_ERROR_TYPE = new Map<SObjectField, ScvRecordError.Type>{
    Contact.Email__c => ScvRecordError.Type.NO_CON_EMAIL,
    Contact.LastName => ScvRecordError.Type.NO_CON_NAME
  };
  private List<ScvResolutionResult> resolutionResult {
    get {
      if (this.resolutionResult == null) {
        this.resolutionResult = new List<ScvResolutionResult>();
      }
      return this.resolutionResult;
    }
    private set;
  }
  @TestVisible
  private Set<SObjectField> fieldsToValidate;

  public ScvContactValidatorV1() {
    this.fieldsToValidate = new Set<SObjectField>();
    this.fieldsToValidate.add(RECORD_IDENTIFIER_FIELD);
    this.fieldsToValidate.addAll(MANDATORY_FIELDS);
  }

  public ScvContactValidatorV1(Set<SObjectField> fieldsToValidate) {
    this.fieldsToValidate = fieldsToValidate;
    this.fieldsToValidate.add(RECORD_IDENTIFIER_FIELD);
    this.fieldsToValidate.addAll(MANDATORY_FIELDS);
  }

  @SuppressWarnings('PMD.EmptyIfStmt,PMD.EmptyStatementBlock')
  public List<Contact> getValidRecords(List<Contact> recordsToValidate) {
    List<Contact> validContacts = new List<Contact>();

    for (Contact c : recordsToValidate) {
      if (c.Id == null) {
        //we can't tie this failure back to a specific record
        //TODO - decide if a generic error should be created
        continue;
      }
      Set<SObjectField> fieldErrors = new Set<SObjectField>();
      for (SObjectField field : this.fieldsToValidate) {
        if (c?.get(field) == null || c?.get(field) == '') {
          //validation failure - a validation field has not been supplied
          fieldErrors.add(field);
        }
      }
      if (fieldErrors.isEmpty()) {
        //A valid record for further processing
        validContacts.add(c);
        continue;
      } else {
        //Create an error resolution result
        List<SObjectField> fieldErrorsList = new List<SObjectField>(
          fieldErrors
        );
        ScvRecordError.Type errorType = getErrorType(fieldErrorsList);
        this.resolutionResult.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(errorType, fieldErrorsList)
          )
        );
      }
    }
    return validContacts;
  }

  public List<ScvResolutionResult> getResolutionResults() {
    return this.resolutionResult;
  }

  public SObjectType getSObjectType() {
    return Contact.SObjectType;
  }

  public String getRecordIdentifierField() {
    return RECORD_IDENTIFIER_FIELD.toString();
  }

  @TestVisible
  private ScvRecordError.Type getErrorType(List<SObjectField> fieldErrors) {
    ScvRecordError.Type result = ScvRecordError.Type.REC_GEN_ERROR;
    if (
      fieldErrors.size() == 1 && FIELD_TO_ERROR_TYPE.containsKey(fieldErrors[0])
    ) {
      result = FIELD_TO_ERROR_TYPE.get(fieldErrors[0]);
    } else if (fieldErrors.size() > 1) {
      result = ScvRecordError.Type.REC_VAL_MULTI;
    }
    return result;
  }
}
