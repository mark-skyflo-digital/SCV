/**
 * Logical matching between canonical request Contacts and existing Contacts,
 * prepares records for creation when no match is found. It runs with sharing,
 * so depends on a running user with the correct SCV permissions.
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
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

  /**
   * Creates a new ScvContactMatcher
   * @param sourceRecordIdToParentUid - map linking a source record id to it's parent
   * record's UID E.g., '003Pt00000XFJ5vIAH'=>'IUKO-000117'
   * @param sourceSystem The origin source system for request records
   */
  public ScvContactMatcher(
    Map<String, String> sourceRecordIdToParentUid,
    ScvSourceSystem sourceSystem
  ) {
    this.sourceRecordIdToParentUid = sourceRecordIdToParentUid;
    this.sourceSystem = sourceSystem;
  }

  /**
   * Processes valid request Contacts to produce resolution results
   * where a final result is known (match or error), or reocords to create
   * where no final result is determined
   * @param validRecords Request validated canonical Contact records
   */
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
      this.contactsToCreate.addAll(
        matchToRecords(duplicateRecordIdToRecord.values(), false)
      );
    }
  }

  /**
   * Linkage map
   * @return Map that allows a 'record identifer' to be used to lookup the
   * source system record Id, E.g., using an Email to determine the source system record id
   * 'test@test.com' => '003Pt00000adfiRIAQ'
   */
  public Map<String, String> getRecordIdentifierToSourceId() {
    return this.emailToSourceId;
  }

  /**
   * The SObjectType that this matcher processes
   * @return The SObjectType
   */
  public SObjectType getSObjectType() {
    return Contact.SObjectType;
  }

  //UTILS
  /**
   * Utility method: Initial checking of request records to identify duplicates, populate
   * record linkage constructs, and normalise data
   * @param passedRecords Request records
   * @return The processed records
   */
  @TestVisible
  private List<Contact> preprocessRecords(List<Contact> passedRecords) {
    List<Contact> preprocessedRecords = new List<Contact>();
    for (Contact c : passedRecords) {
      //normalise email case
      c.Email = c.Email?.toLowerCase();
      c.Email__c = c.Email__c?.toLowerCase();
      if (emailToSourceId.containsKey(c.Email__c)) {
        //Duplicate email handling
        duplicateRecordIdToRecord.put(c.ContactSource__c, c);
      } else {
        this.emailToSourceId.put(c.Email__c, c.ContactSource__c);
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
        SELECT Id, LastName, Email__c, SCV_UID__c
        FROM Contact
        WHERE SCV_UID__c != NULL AND Email__c IN :emailsToSearch
        WITH USER_MODE
        ORDER BY LastModifiedDate DESC
      ];
  }

  @TestVisible
  private void populateLinkages(List<Contact> retrievedRecords) {
    for (Contact c : retrievedRecords) {
      if (
        c.Email__c != null &&
        c.Email__c != '' &&
        emailToUid.containsKey(c.Email__c)
      ) {
        continue; //duplicate Contact.Email__c in retrieved records
      } else if (c.SCV_UID__c == null || c.SCV_UID__c == '') {
        continue;
      }
      emailToUid.put(c.Email__c, c.SCV_UID__c);
      emailToMasterCrmId.put(c.Email__c, c.Id);
    }
  }

  @SuppressWarnings(
    'PMD.CognitiveComplexity, PMD.AvoidDebugStatements'
  ) //Justification: necessary complexity; Handling debug
  @TestVisible
  private List<Contact> matchToRecords(
    List<Contact> validRecords,
    Boolean isCreate
  ) {
    Map<String, String> parentUidToParentId = getParentAccountUidToAccountId();
    List<Contact> recordsToCreate = new List<Contact>();
    for (Contact c : validRecords) {
      if (
        c.Email__c != null &&
        c.Email__c != '' &&
        emailToUid.containsKey(c.Email__c)
      ) {
        //EMAIL MATCH
        System.debug(LoggingLevel.INFO, 'SCV MATCH: Email');
        if (duplicateRecordIdToRecord.containsKey(c.ContactSource__c)) {
          duplicateRecordIdToRecord.remove(c.ContactSource__c);
        }
        ScvResolutionResult result = new ScvResolutionResult(
          c.ContactSource__c, // source system record id
          emailToUid.get(c.Email__c), // UID
          emailToMasterCrmId.get(c.Email__c), // masterCrmId
          new List<ScvRecordError>()
        );
        childIdToResolutionResults.put(c.ContactSource__c, result);
      } else {
        //NO MATCH
        System.debug(LoggingLevel.INFO, 'SCV MATCH: NO MATCH');
        if (
          this.sourceRecordIdToParentUid.containsKey(c.ContactSource__c) &&
          parentUidToParentId.containsKey(
            this.sourceRecordIdToParentUid.get(c.ContactSource__c)
          )
        ) {
          //Able to resolve the parent account
          Id parentAccountId = parentUidToParentId.get(
            this.sourceRecordIdToParentUid.get(c.ContactSource__c)
          );
          System.debug(LoggingLevel.INFO, 'SCV MATCH: CREATE NEW CONTACT');
          // Create new contact under resolved parent account
          if (isCreate) {
            c.AccountId = parentAccountId; //set AccountId to the parent account's Id
            c.Id = null; // Nullify the Id as creating a new record
            c.ContactSource__c = String.valueOf(this.sourceSystem); //Set Source to actual source system value (E.g., 'BG')
            recordsToCreate.add(c); //unmatched records
          }
        } else {
          //Could not resolve parent account
          System.debug(LoggingLevel.INFO, 'SCV MATCH: NO PARENT ACCOUNT MATCH');
          ScvResolutionResult result = new ScvResolutionResult(
            c.ContactSource__c, // source system record id
            '', // UID
            '', // masterCrmId
            ScvRecordError.parseErrors(
              ScvRecordError.Type.NO_CON_PARENT,
              new List<String>{ 'Account' }
            ) // Custom error
          );
          childIdToResolutionResults.put(c.ContactSource__c, result);
        }
      }
    }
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

  /**
   * The request records identified as duplicates
   * @return The duplicate records
   */
  public List<Contact> getDuplicateRecords() {
    return this.duplicateRecordIdToRecord.values();
  }

  /**
   * Setter for exisitng records to provide a match corpus of records
   * in duplicate management and test scenarios
   * @param existingRecords The records to set as existing records
   */
  public void setExistingRecords(List<SObject> existingRecords) {
    this.existingContacts = existingRecords;
  }

  /**
   * Returns the records prepared for creation by the matching process
   * @return The records prepared for creation
   */
  public List<Contact> getRecordsToCreate() {
    return this.contactsToCreate;
  }

  /**
   * Provides the resolution results (matches or terminal result request records)
   * @return Resolution results organisaed by child record Id => resolution result
   */
  public Map<String, ScvResolutionResult> getChildIdToResolutionResults() {
    return this.childIdToResolutionResults;
  }

  /**
   * Returns the source system this matcher has been created to use with
   * @return The source system
   */
  public ScvSourceSystem getSourceSystem() {
    return this.sourceSystem;
  }
}
