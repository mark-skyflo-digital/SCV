public with sharing class ScvAccountValidatorV1 implements ScvRecordValidator {
  private List<ScvResolutionResult> resolutionResult {
    get {
      if (this.resolutionResult == null) {
        this.resolutionResult = new List<ScvResolutionResult>();
      }
      return this.resolutionResult;
    }
    private set;
  }
  private SObjectField recordIdentifierField = Account.Name;

  @SuppressWarnings('PMD.EmptyIfStmt,PMD.EmptyStatementBlock')
  public List<Account> getValidRecords(List<Account> recordsToValidate) {
    List<Account> validAccs = new List<Account>();

    for (Account a : recordsToValidate) {
      if (
        a.get(getRecordIdentifierField()) == null ||
        a.get(getRecordIdentifierField()) == ''
      ) {
        //If no name is supplied, then we can't resolve the UID
        this.resolutionResult.add(
          new ScvResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(
              ScvRecordError.Type.NO_ACC_NAME,
              new List<String>{ 'Name' }
            ) // Custom error
          )
        );
      } else if (a.Id == null) {
        //we can't tie this failure back to a specific record
        //TODO - decide if a generic error should be created
      } else {
        //A valid Account for further processing
        validAccs.add(a);
      }
    }
    return validAccs;
  }

  public List<ScvResolutionResult> getResolutionResults() {
    return this.resolutionResult;
  }

  public SObjectType getSObjectType() {
    return Account.SObjectType;
  }

  public String getRecordIdentifierField() {
    return recordIdentifierField.toString();
  }
}
