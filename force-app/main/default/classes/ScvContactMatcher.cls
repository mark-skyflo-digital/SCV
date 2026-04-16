public with sharing class ScvContactMatcher implements ScvRecordMatcher {
  private Map<String, ScvResolutionResult> childIdToResolutionResults {
    get {
      if (this.childIdToResolutionResults == null) {
        this.childIdToResolutionResults = new Map<String, ScvResolutionResult>();
      }
      return this.childIdToResolutionResults;
    }
    set;
  }
  private ScvSourceSystem sourceSystem;
  @TestVisible
  private List<Contact> contactsToCreate = new List<Contact>();
  private List<Contact> existingContacts;
  @TestVisible
  private Map<String, Contact> duplicateRecordIdToRecord = new Map<String, Contact>();
  private Map<String, String> sourceRecordIdToParentUid = new Map<String, String>();
  @TestVisible
  private List<Account> parentAccounts;

  //RECORD LINKAGES
  @TestVisible
  private Map<String, String> emailToSourceId = new Map<String, String>();
  @TestVisible
  private Map<String, String> emailToUid = new Map<String, String>();
  @TestVisible
  private Map<String, String> emailToMasterCrmId = new Map<String, String>();
  //

  public ScvContactMatcher(
    Map<String, String> sourceRecordIdToParentUid,
    ScvSourceSystem sourceSystem
  ) {
    this.sourceRecordIdToParentUid = sourceRecordIdToParentUid;
    this.sourceSystem = sourceSystem;
  }

  public void processRecords(List<Contact> validRecords) {
    // 1. Pre-process passed accounts for matching
    List<Contact> preprocessedRecords = preprocessRecords(validRecords);

    // 2 Retrieve Accounts with matching names or company numbers to source Accounts
    List<Contact> retrievedRecords = getExistingRecords(
      this.emailToSourceId.keySet()
    );

    // 3. Create maps to tie records together
    populateLinkages(retrievedRecords);

    // 4. Perform match to existing accounts
    this.contactsToCreate = matchToRecords(preprocessedRecords, true);

    //check duplicate records for matches to existing records
    //NOTE: this only matches dupes to existing records, a two phase approach is needed to match dupes to newly created records
    if (duplicateRecordIdToRecord.size() > 0) {
      System.debug(
        'XXX duplicateRecordIdToRecord.values(): ' +
        duplicateRecordIdToRecord.values()
      );
      this.contactsToCreate.addAll(
        matchToRecords(duplicateRecordIdToRecord.values(), false)
      );
    }
  }

  public Map<String, String> getRecordIdentifierToSourceId() {
    return this.emailToSourceId;
  }

  public SObjectType getSObjectType() {
    return Contact.SObjectType;
  }

  //UTILS
  @TestVisible
  private List<Contact> preprocessRecords(List<Contact> passedRecords) {
    List<Contact> preprocessedRecords = new List<Contact>();
    for (Contact c : passedRecords) {
      //normalise email case
      c.Email = c.Email?.toLowerCase();
      c.Email__c = c.Email__c?.toLowerCase();
      if (emailToSourceId.containsKey(c.Email__c)) {
        //Duplicate email handling
        duplicateRecordIdToRecord.put(c.ContactSource, c);
      } else {
        this.emailToSourceId.put(c.Email__c, c.ContactSource);
        preprocessedRecords.add(c);
      }
    }
    System.debug('*** preprocessedRecords: ' + preprocessedRecords);
    System.debug('*** emailToSourceId: ' + this.emailToSourceId);
    return preprocessedRecords;
  }

  @TestVisible
  private List<Contact> getExistingRecords(Set<String> emailsToSearch) {
    System.debug('emailsToSearch: ' + emailsToSearch);
    //TODO - ORDER BY LastModifiedDate DESC needs to be confirmed as the method for sorting multiple matches
    return this.existingContacts ??
      [
        SELECT Id, LastName, Email__c, SCV_UID__c
        FROM Contact
        WHERE SCV_UID__c != NULL AND Email__c IN :emailsToSearch
        WITH USER_MODE
        ORDER BY LastModifiedDate DESC
      ];
  }

  @TestVisible
  private void populateLinkages(List<Contact> retrievedRecords) {
    System.debug('*** retrievedRecords: ' + retrievedRecords);
    System.debug('*** pre emailToUid: ' + emailToUid);
    for (Contact c : retrievedRecords) {
      if (
        c.Email__c != null &&
        c.Email__c != '' &&
        emailToUid.containsKey(c.Email__c)
      ) {
        continue; //duplicate Contact.Email__c in retrieved records
      } else if (c.SCV_UID__c == null || c.SCV_UID__c == '') {
        System.debug(
          LoggingLevel.INFO,
          'No contact SCV_UID__c for Id:  ' + c.ContactSource
        );
        continue;
      }
      emailToUid.put(c.Email__c, c.SCV_UID__c);
      emailToMasterCrmId.put(c.Email__c, c.Id);
    }
    System.debug('*** post emailToUid: ' + emailToUid);
  }

  @SuppressWarnings(
    'PMD.CognitiveComplexity'
  ) //Justification: necessary complexity
  @TestVisible
  private List<Contact> matchToRecords(
    List<Contact> validRecords,
    Boolean isCreate
  ) {
    Map<String, String> parentUidToParentId = getParentAccountUidToAccountId();
    List<Contact> recordsToCreate = new List<Contact>();
    for (Contact c : validRecords) {
      System.debug(' ');
      System.debug('*** c.Id:' + c.Id);
      System.debug('*** c.LastName: ' + c.LastName);
      System.debug('*** c.Email__c: ' + c.Email__c);
      System.debug('*** emailToUid: ' + this.emailToUid);
      if (
        c.Email__c != null &&
        c.Email__c != '' &&
        emailToUid.containsKey(c.Email__c)
      ) {
        //EMAIL MATCH
        System.debug('*** MATCH: Email');
        if (duplicateRecordIdToRecord.containsKey(c.ContactSource)) {
          duplicateRecordIdToRecord.remove(c.ContactSource);
        }
        ScvResolutionResult result = new ScvResolutionResult(
          c.ContactSource, // source system record id
          emailToUid.get(c.Email__c), // UID
          emailToMasterCrmId.get(c.Email__c), // masterCrmId
          new List<ScvRecordError>()
        );
        childIdToResolutionResults.put(c.ContactSource, result);
      } else {
        //NO MATCH
        System.debug('*** NO MATCH');
        if (
          this.sourceRecordIdToParentUid.containsKey(c.ContactSource) &&
          parentUidToParentId.containsKey(
            this.sourceRecordIdToParentUid.get(c.ContactSource)
          )
        ) {
          //Able to resolve the parent account
          Id parentAccountId = parentUidToParentId.get(
            this.sourceRecordIdToParentUid.get(c.ContactSource)
          );
          System.debug('*** CREATE NEW CONTACT');
          // Create new contact under resolved parent account
          if (isCreate) {
            c.AccountId = parentAccountId; //set AccountId to the parent account's Id
            c.Id = null; // Nullify the Id as creating a new record
            //c.ContactSource = String.valueOf(this.sourceSystem); //Set Source to actual source system value (E.g., 'BG')
            c.ContactSource = null; //clear temporary storage of child system id
            recordsToCreate.add(c); //unmatched records
          }
        } else {
          //Could not resolve parent account
          System.debug('*** NO PARENT ACCOUNT MATCH');
          ScvResolutionResult result = new ScvResolutionResult(
            c.ContactSource, // source system record id
            '', // UID
            '', // masterCrmId
            ScvRecordError.parseErrors(
              ScvRecordError.Type.NO_CON_PARENT,
              new List<String>{ 'Account' }
            ) // Custom error
          );
          childIdToResolutionResults.put(c.ContactSource, result);
        }
      }
    }
    System.debug('*** recordsToCreate: ' + recordsToCreate);
    return recordsToCreate;
  }

  private Map<String, Id> getParentAccountUidToAccountId() {
    Map<String, Id> parentAccountMap = new Map<String, Id>();
    List<Account> parentAccounts = getParentAccounts(
      new Set<String>(this.sourceRecordIdToParentUid.values())
    );
    for (Account a : parentAccounts) {
      parentAccountMap.put(a.SCV_UID__c, a.Id);
    }
    System.debug('£££ parentAccountMap: ' + parentAccountMap);
    return parentAccountMap;
  }

  private List<Account> getParentAccounts(Set<String> parentAccountUids) {
    List<Account> parentAccount = this.parentAccounts ??
      [
        SELECT Id, SCV_UID__c
        FROM Account
        WHERE SCV_UID__c IN :parentAccountUids
        WITH USER_MODE
      ];
    return parentAccount;
  }

  public List<Contact> getDuplicateRecords() {
    return this.duplicateRecordIdToRecord.values();
  }

  public void setExistingRecords(List<SObject> existingRecords) {
    this.existingContacts = existingRecords;
  }

  public List<Contact> getRecordsToCreate() {
    return this.contactsToCreate;
  }

  public Map<String, ScvResolutionResult> getChildIdToResolutionResults() {
    return this.childIdToResolutionResults;
  }

  public ScvSourceSystem getSourceSystem() {
    return this.sourceSystem;
  }
}
