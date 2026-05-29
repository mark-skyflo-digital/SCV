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
  private Map<Id, Account> parentAccountIdToParentAccount;
  private Map<String, Id> parentAccountUidToAccountId;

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
      if (emailToSourceId.containsKey(c.Email)) {
        //Duplicate email handling
        duplicateRecordIdToRecord.put(c.ContactSource__c, c);
      } else {
        this.emailToSourceId.put(c.Email, c.ContactSource__c);
        preprocessedRecords.add(c);
      }
    }
    return preprocessedRecords;
  }

  @TestVisible
  private List<Contact> getExistingRecords(Set<String> emailsToSearch) {
    //ORDER BY CreatedDate ASC confirmed by SCV-143
    return this.existingContacts ??
      [
        SELECT Id, LastName, Email, SCV_UID__c
        FROM Contact
        WHERE SCV_UID__c != NULL AND Email IN :emailsToSearch
        WITH USER_MODE
        ORDER BY CreatedDate ASC
      ];
  }

  @TestVisible
  private void populateLinkages(List<Contact> retrievedRecords) {
    for (Contact c : retrievedRecords) {
      if (c.Email != null && c.Email != '' && emailToUid.containsKey(c.Email)) {
        continue; //duplicate Contact.Email in retrieved records
      } else if (c.SCV_UID__c == null || c.SCV_UID__c == '') {
        continue; // SCV_UID__c field not retrieved
      }
      emailToUid.put(c.Email, c.SCV_UID__c);
      emailToMasterCrmId.put(c.Email, c.Id);
    }
  }

  @SuppressWarnings('PMD.AvoidDebugStatements') //Justification: Handling debug
  @TestVisible
  private List<Contact> matchToRecords(
    List<Contact> validRecords,
    Boolean isCreate
  ) {
    getParentAccountMaps();
    List<Contact> recordsToCreate = new List<Contact>();
    for (Contact c : validRecords) {
      String sourceSystemRecordId = c.ContactSource__c;
      if (c.Email != null && c.Email != '' && emailToUid.containsKey(c.Email)) {
        //EMAIL MATCH
        System.debug(LoggingLevel.INFO, 'SCV MATCH: Email');
        duplicateRecordIdToRecord.remove(sourceSystemRecordId); //duplicate handling

        ScvResolutionResult result = new ScvResolutionResult(
          sourceSystemRecordId, // source system record id
          emailToUid.get(c.Email), // UID
          emailToMasterCrmId.get(c.Email), // masterCrmId
          new List<ScvRecordError>()
        );
        childIdToResolutionResults.put(sourceSystemRecordId, result);
        continue;
      }
      //
      //NO MATCH
      System.debug(LoggingLevel.INFO, 'SCV MATCH: NO MATCH');
      if (resolvedParentAccount(sourceSystemRecordId)) {
        //Able to resolve the parent account
        Id parentAccountId = this.parentAccountUidToAccountId.get(
          this.sourceRecordIdToParentUid.get(sourceSystemRecordId)
        );
        Account parentAccount = this.parentAccountIdToParentAccount.get(
          parentAccountId
        );
        //Check if Parent Account is a person account
        if (parentAccount != null && parentAccount.IsPersonAccount) {
          //Parent account resolves to a person account
          System.debug(
            LoggingLevel.INFO,
            'SCV MATCH: PERSON ACCOUNT PARENT HANDLING'
          );
          this.emailToUid.put(c.Email, parentAccount.SCV_UID__pc);
          this.emailToMasterCrmId.put(c.Email, parentAccount.PersonContactId);
          ScvResolutionResult result = new ScvResolutionResult(
            sourceSystemRecordId, // source system record id
            parentAccount.SCV_UID__pc, // person UID
            parentAccount.PersonContactId, // masterCrmId of the contact Person Accoun element
            new List<ScvRecordError>()
          );
          childIdToResolutionResults.put(sourceSystemRecordId, result);
          continue;
        }
        // Create new contact under resolved parent account
        if (isCreate) {
          System.debug(LoggingLevel.INFO, 'SCV MATCH: CREATE NEW CONTACT');
          c.AccountId = parentAccountId; //set AccountId to the parent account's Id
          c.Id = null; // Nullify the Id as creating a new record
          c.ContactSource__c = String.valueOf(this.sourceSystem); //Set Source to actual source system value (E.g., 'BG')
          recordsToCreate.add(c); //unmatched records
          continue;
        }
        continue;
      }

      //Fallback - Could not resolve parent account
      System.debug(LoggingLevel.INFO, 'SCV MATCH: NO PARENT ACCOUNT MATCH');
      ScvResolutionResult result = new ScvResolutionResult(
        sourceSystemRecordId, // source system record id
        '', // UID
        '', // masterCrmId
        ScvRecordError.parseErrors(
          ScvRecordError.Type.NO_CON_PARENT,
          new List<String>{ 'Account' }
        ) // Custom error
      );
      childIdToResolutionResults.put(sourceSystemRecordId, result);
    }
    return recordsToCreate;
  }

  private void getParentAccountMaps() {
    List<Account> parentAccounts = getParentAccounts(
      new Set<String>(this.sourceRecordIdToParentUid.values())
    );
    Map<String, Id> uidToAccountId = new Map<String, Id>();
    Map<Id, Account> idToParentAccount = new Map<Id, Account>();

    for (Account a : parentAccounts) {
      uidToAccountId.put(a.SCV_UID__c, a.Id);
      idToParentAccount.put(a.Id, a);
    }
    this.parentAccountUidToAccountId = uidToAccountId;
    this.parentAccountIdToParentAccount = idToParentAccount;
  }

  private List<Account> getParentAccounts(Set<String> parentAccountUids) {
    List<Account> parentAccount = this.parentAccounts ??
      [
        SELECT Id, SCV_UID__c, IsPersonAccount, SCV_UID__pc, PersonContactId
        FROM Account
        WHERE SCV_UID__c IN :parentAccountUids
        WITH USER_MODE
      ];
    return parentAccount;
  }

  private boolean resolvedParentAccount(String sourceSystemRecordId) {
    return this.sourceRecordIdToParentUid.containsKey(sourceSystemRecordId) &&
      this.parentAccountUidToAccountId.containsKey(
        this.sourceRecordIdToParentUid.get(sourceSystemRecordId)
      );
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
