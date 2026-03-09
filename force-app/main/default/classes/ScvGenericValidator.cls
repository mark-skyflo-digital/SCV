public with sharing class ScvGenericValidator implements ScvRecordValidator {
  private SObjectType sObjectType;
  private SObjectField recordIdentifierField;
  private Map<SObjectField, ScvRecordError.Type> fieldToErrorType;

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
  private Set<SObjectField> fieldsToValidate = new Set<SObjectField>();

  public ScvGenericValidator(
    SObjectType sobjectType,
    SObjectField recordIdentifierField,
    Set<SObjectField> mandatoryFields,
    Map<SObjectField, ScvRecordError.Type> fieldToErrorType
  ) {
    this.sObjectType = sobjectType;
    this.recordIdentifierField = recordIdentifierField;
    this.fieldsToValidate.add(recordIdentifierField);
    this.fieldsToValidate.addAll(mandatoryFields);
    this.fieldToErrorType = fieldToErrorType;
  }

  @SuppressWarnings('PMD.EmptyIfStmt,PMD.EmptyStatementBlock')
  public List<SObject> getValidRecords(List<SObject> recordsToValidate) {
    List<SObject> validRecords = new List<SObject>();

    for (SObject rec : recordsToValidate) {
      if (rec.Id == null) {
        //we can't tie this failure back to a specific record
        //TODO - decide if a generic error should be created
        continue;
      }
      Set<SObjectField> fieldErrors = new Set<SObjectField>();
      for (SObjectField field : this.fieldsToValidate) {
        if (rec?.get(field) == null || rec?.get(field) == '') {
          //validation failure - a validation field has not been supplied
          fieldErrors.add(field);
        }
      }
      if (fieldErrors.isEmpty()) {
        //A valid record for further processing
        validRecords.add(rec);
        continue;
      } else {
        //Create an error resolution result
        List<SObjectField> fieldErrorsList = new List<SObjectField>(
          fieldErrors
        );
        ScvRecordError.Type errorType = getErrorType(fieldErrorsList);
        this.resolutionResult.add(
          new ScvResolutionResult(
            rec.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(errorType, fieldErrorsList)
          )
        );
      }
    }
    return validRecords;
  }

  public List<ScvResolutionResult> getResolutionResults() {
    return this.resolutionResult;
  }

  public SObjectType getSObjectType() {
    return this.sObjectType;
  }

  public String getRecordIdentifierField() {
    return this.recordIdentifierField.toString();
  }

  @TestVisible
  private ScvRecordError.Type getErrorType(List<SObjectField> fieldErrors) {
    ScvRecordError.Type result = ScvRecordError.Type.REC_GEN_ERROR;
    if (
      fieldErrors.size() == 1 &&
      this.fieldToErrorType.containsKey(fieldErrors[0])
    ) {
      result = this.fieldToErrorType.get(fieldErrors[0]);
    } else if (fieldErrors.size() > 1) {
      result = ScvRecordError.Type.REC_VAL_MULTI;
    }
    return result;
  }
}
