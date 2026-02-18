public with sharing class ScvContactMatcher implements ScvRecordMatcher {
  private List<ScvResolutionResult> resolutionResults {
    get {
      if (this.resolutionResults == null) {
        this.resolutionResults = new List<ScvResolutionResult>();
      }
      return this.resolutionResults;
    }
    set;
  }
  @TestVisible
  private List<Contact> contactsToCreate = new List<Contact>();
  @TestVisible
  private List<Contact> existingContacts;

  //RECORD LINKAGES
  @TestVisible
  private Map<String, Id> emailToSourceId = new Map<String, Id>();
  @TestVisible
  private Map<String, String> emailToUid = new Map<String, String>();
  @TestVisible
  private Map<String, String> emailToMasterCrmId = new Map<String, String>();
  //

  public List<ScvResolutionResult> getResolutionResults() {
    return this.resolutionResults;
  }

  public List<Contact> getRecordsToCreate(List<Contact> validRecords) {
    // 1. Pre-process passed accounts for matching
    List<Contact> preprocessedRecords = preprocessRecords(validRecords);

    // 2 Retrieve Accounts with matching names or company numbers to source Accounts
    List<Contact> retrievedRecords = getExistingRecords(
      this.emailToSourceId.keySet()
    );

    // 3. Create maps to tie records together
    populateLinkages(retrievedRecords);

    // 4. Perform match to existing accounts
    this.contactsToCreate = matchToRecords(preprocessedRecords);

    return this.contactsToCreate;
  }

  public Map<String, Id> getRecordIdentifierToSourceId() {
    return this.emailToSourceId;
  }

  //UTILS
  @TestVisible
  private List<Contact> preprocessRecords(List<Contact> passedRecords) {
    List<Contact> preprocessedRecords = new List<Contact>();
    for (Contact c : passedRecords) {
      if (emailToSourceId.containsKey(c.Email)) {
        //Duplicate emails are not permitted in a single request
        this.resolutionResults.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(ScvRecordError.Type.DUPE_EMAIL) // Custom error
          )
        );
      } else {
        this.emailToSourceId.put(c.Email, c.Id);
        preprocessedRecords.add(c);
      }
    }
    return preprocessedRecords;
  }

  @TestVisible
  private List<Contact> getExistingRecords(Set<String> emailsToSearch) {
    //TODO - ORDER BY LastModifiedDate DESC needs to be confirmed as the method for sorting multiple matches
    return this.existingContacts ??
      [
        SELECT Id, LastName, Email, SCV_UID__c
        FROM Contact
        WHERE SCV_UID__c != NULL AND Email IN :emailsToSearch
        WITH USER_MODE
        ORDER BY LastModifiedDate DESC
      ];
  }

  @TestVisible
  private void populateLinkages(List<Contact> retrievedRecords) {
    for (Contact c : retrievedRecords) {
      if (c.Email != null && c.Email != '' && emailToUid.containsKey(c.Email)) {
        continue; //duplicate Contact.Email in retrieved records
      }
      emailToUid.put(c.Email, c.SCV_UID__c);
      emailToMasterCrmId.put(c.Email, c.Id);
    }
  }

  private List<Contact> matchToRecords(List<Contact> validRecords) {
    List<Contact> recordsToCreate = new List<Contact>();
    for (Contact c : validRecords) {
      System.debug('*** c.Id:' + c.Id);
      System.debug('*** c.Name: ' + c.Name);
      System.debug('*** c.Email: ' + c.Email);
      if (c.Email != null && c.Email != '' && emailToUid.containsKey(c.Email)) {
        //EMAIL MATCH
        System.debug('*** MATCH: Email');
        resolutionResults.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            emailToUid.get(c.Email), // UID
            emailToMasterCrmId.get(c.Email), // masterCrmId
            new List<ScvRecordError>()
          )
        );
      } else {
        //NO MATCH => create new
        System.debug('*** NO MATCH');
        c.Id = null; // nullify the Id as creating a new account
        recordsToCreate.add(c); //unmatched accounts
      }
    }
    System.debug('*** recordsToCreate: ' + recordsToCreate);
    return recordsToCreate;
  }
}
