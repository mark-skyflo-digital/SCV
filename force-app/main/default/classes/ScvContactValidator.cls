public with sharing class ScvContactValidator implements ScvRecordValidator {
  private List<ScvResolutionResult> resolutionResult {
    get {
      if (this.resolutionResult == null) {
        this.resolutionResult = new List<ScvResolutionResult>();
      }
      return this.resolutionResult;
    }
    private set;
  }

  @SuppressWarnings('PMD.EmptyIfStmt,PMD.EmptyStatementBlock')
  public List<Contact> getValidRecords(List<Contact> recordsToValidate) {
    List<Contact> validContacts = new List<Contact>();

    for (Contact c : recordsToValidate) {
      if (c.LastName == null || c.LastName == '') {
        //If no last name is supplied, then we can't resolve the UID
        this.resolutionResult.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(
              ScvRecordError.Type.NO_CON_NAME,
              new List<String>{ 'LastName' }
            ) // Custom error
          )
        );
      } else if (c.Email__c == null || c.Email__c == '') {
        this.resolutionResult.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(
              ScvRecordError.Type.NO_CON_EMAIL,
              new List<String>{ 'Email' }
            ) // Custom error
          )
        );
      } else if (c.Id == null) {
        //we can't tie this failure back to a specific record
        //TODO - decide if a generic error should be created
      } else {
        //A valid record for further processing
        validContacts.add(c);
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
}
