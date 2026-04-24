/**
 * Provides generic validations for both Account and Contact objects
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public with sharing class ScvGenericValidator implements ScvRecordValidator {
  private SObjectType sObjectType;
  private SObjectField recordIdentifierField;
  private Map<SObjectField, ScvRecordError.Type> fieldToErrorType;
  private Map<String, ScvResolutionResult> childIdToResolutionResults {
    get {
      if (this.childIdToResolutionResults == null) {
        this.childIdToResolutionResults = new Map<String, ScvResolutionResult>();
      }
      return this.childIdToResolutionResults;
    }
    set;
  }
  @TestVisible
  private Set<SObjectField> fieldsToValidate = new Set<SObjectField>();

  /**
   *  Creates a generic validator
   * @param sobjectType Specifc SObject type to handle
   * @param recordIdentifierField Field used to identify this record (Name, Email, etc.)
   * @param mandatoryFields Fields that must be present and populated on records
   * @param fieldToErrorType Maps fields to their error type
   */
  @SuppressWarnings(
    'PMD.ExcessiveParameterList'
  ) //Justification: Required to preserve generic structure supporting multiple SObjects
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

  /**
   * Accepts un-validated records and validates them, stripping invalid records,
   * creating resolution results for failed records
   * @param recordsToValidate Unvalidated records to validate
   * @return Valid records
   */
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
        ScvResolutionResult result = new ScvResolutionResult(
          rec.Id, // source system record id
          '', // No UID as failure
          '', // No masterCrmId as failure
          ScvRecordError.parseErrors(errorType, fieldErrorsList)
        );
        this.childIdToResolutionResults.put(rec.Id, result);
      }
    }
    return validRecords;
  }

  /**
   * The SObjectType that this selector processes
   * @return The SObjectType
   */
  public SObjectType getSObjectType() {
    return this.sObjectType;
  }

  /**
   * Gets the specified record identifier field as a string
   * @return The specific field used to identify records
   */
  public String getRecordIdentifierField() {
    return this.recordIdentifierField.toString();
  }

  /**
   * Gets the resolution results
   * @return The resolution results
   */
  public List<ScvResolutionResult> getResolutionResults() {
    return this.childIdToResolutionResults.values();
  }

  /**
   * Provides the resolution results (matches or terminal result request records)
   * @return Resolution results organisaed by child record Id => resolution result
   */
  public Map<String, ScvResolutionResult> getChildIdToResolutionResults() {
    return this.childIdToResolutionResults;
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
