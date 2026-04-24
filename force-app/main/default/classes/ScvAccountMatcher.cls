/**
 * Logical matching between canonical request Accounts and existing Accounts,
 * prepares records for creation when no match is found. It runs with sharing,
 * so depends on a running user with the correct SCV permissions.
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public with sharing class ScvAccountMatcher implements ScvRecordMatcher {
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
  private List<Account> accountsToCreate = new List<Account>();
  private List<Account> existingAccounts;
  @TestVisible
  private Map<String, Account> duplicateRecordIdToRecord = new Map<String, Account>();
  //RECORD LINKAGES
  @TestVisible
  private Map<String, String> accountNameToSourceId = new Map<String, String>();
  @TestVisible
  private Map<String, String> companyNumberToSourceId = new Map<String, String>();
  @TestVisible
  private Map<String, String> accountNameToUid = new Map<String, String>();
  @TestVisible
  private Map<String, String> accountNameToMasterCrmId = new Map<String, String>();
  @TestVisible
  private Map<String, String> companyNumberToUid = new Map<String, String>();
  @TestVisible
  private Map<String, String> companyNumberToMasterCrmId = new Map<String, String>();
  //

  /**
   * Creates a new ScvAccountMatcher
   * @param sourceSystem The origin source system for request records
   */
  public ScvAccountMatcher(ScvSourceSystem sourceSystem) {
    this.sourceSystem = sourceSystem;
  }

  /**
   * Processes valid request Accounts to produce resolution results
   * where a final result is known (match or error), or reocords to create
   * where no final result is determined
   * @param validAccs Request validated canonical Account records
   */
  public void processRecords(List<Account> validAccs) {
    // 1. Pre-process passed accounts for matching
    List<Account> preprocessedAccounts = preprocessAccounts(validAccs);

    // 2 Retrieve Accounts with matching names or company numbers to source Accounts
    List<Account> retrievedAccounts = getExistingAccounts(
      this.accountNameToSourceId.keySet(),
      this.companyNumberToSourceId.keySet()
    );

    // 3. Create linkages to tie records together
    populateLinkages(retrievedAccounts);

    // 4. Perform match to existing accounts
    this.accountsToCreate = matchToAccounts(preprocessedAccounts, true);

    //check duplicate accounts for matches to existing accounts
    //NOTE: this only matches dupes to existing accounts, a two phase approach is needed to match dupes to newly created records
    if (duplicateRecordIdToRecord.size() > 0) {
      this.accountsToCreate.addAll(
        matchToAccounts(duplicateRecordIdToRecord.values(), false)
      );
    }
  }

  /**
   * Linkage map
   * @return Map that allows a 'record identifer' to be used
   * to lookup the source system record Id
   * @example using the AccountNumber to determine the source system record id
   * '1224345' => '001Pt00000adfiRIAQ'
   */
  public Map<String, String> getRecordIdentifierToSourceId() {
    return this.accountNameToSourceId;
  }

  //UTILS
  /**
   * Utility method: Initial checking of request records to identify duplicates, populate
   * record linkage constructs, and normalise data
   * @param passedAccounts Request records
   * @return The processed Accounts
   */
  @TestVisible
  private List<Account> preprocessAccounts(List<Account> passedAccounts) {
    List<Account> preprocessedAccounts = new List<Account>();
    for (Account a : passedAccounts) {
      if (accountNameToSourceId.containsKey(a.Name.toLowerCase())) {
        //Duplicate name handling
        duplicateRecordIdToRecord.put(a.AccountSource__c, a);
      } else if (
        companyNumberToSourceId.containsKey(a?.AccountNumber?.toLowerCase())
      ) {
        //Duplicate company registration number handling
        duplicateRecordIdToRecord.put(a.AccountSource__c, a);
      } else if (a?.AccountNumber != null && a?.AccountNumber != '') {
        this.companyNumberToSourceId.put(
          a.AccountNumber.toLowerCase(),
          a.AccountSource__c
        );
        this.accountNameToSourceId.put(
          a.Name.toLowerCase(),
          a.AccountSource__c
        );
        preprocessedAccounts.add(a);
      } else {
        this.accountNameToSourceId.put(
          a.Name.toLowerCase(),
          a.AccountSource__c
        );
        preprocessedAccounts.add(a);
      }
    }
    return preprocessedAccounts;
  }

  /**
   * Utility method: Returns existing database records that match matching keys,
   * can be overridden by setting `existingAccounts` in relevamt contexts (Eg.,
   * tests, duplicate handling)
   * @param accountNamesToSearch AccountName search keys
   * @param companyNumbersToSearch AccountNumber search keys
   * @return The database Accounts matching supplied search keys or pre-supplied
   * existing accounts
   */
  @TestVisible
  private List<Account> getExistingAccounts(
    Set<String> accountNamesToSearch,
    Set<String> companyNumbersToSearch
  ) {
    //TODO - ORDER BY LastModifiedDate DESC needs to be confirmed as the method for sorting multiple matches
    return this.existingAccounts ??
      [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE
          SCV_UID__c != NULL
          AND (AccountNumber IN :companyNumbersToSearch
          OR Name IN :accountNamesToSearch)
        WITH USER_MODE
        ORDER BY LastModifiedDate DESC
      ];
  }

  /**
   * Utility method: Creates linkages for Accounts retrived from the database
   * or otherwise supplied existing accounts, including duplicate management
   * of retrived records
   * @param retrievedAccounts Existing Accounts to create linkages for
   */
  @TestVisible
  private void populateLinkages(List<Account> retrievedAccounts) {
    for (Account b : retrievedAccounts) {
      if (
        b.AccountNumber != null &&
        companyNumberToUid.containsKey(b.AccountNumber.toLowerCase())
      ) {
        continue; //duplicate Account.AccountNumber in retrieved accounts
      } else if (accountNameToUid.containsKey(b.Name.toLowerCase())) {
        continue; //dupicate Account.Name in retrieved accounts
      } else if (b.AccountNumber != null) {
        companyNumberToUid.put(b.AccountNumber.toLowerCase(), b.SCV_UID__c);
        companyNumberToMasterCrmId.put(b.AccountNumber.toLowerCase(), b.Id);
      }
      accountNameToUid.put(b.Name.toLowerCase(), b.SCV_UID__c);
      accountNameToMasterCrmId.put(b.Name.toLowerCase(), b.Id);
    }
  }

  /**
   * Utility method: Performs matching between request and exisitng records,
   * in. no-match scenarios, prepares records to be created in the database
   * @param validAccounts Valid Accounts for matching process
   * @param isCreate Sets whether records should be prepared for creation by
   * the matching process
   * @return Accounts that need to be created as a result of not matching to
   * existing database records
   */
  @SuppressWarnings('PMD.AvoidDebugStatements') //Justification: Handling debug
  private List<Account> matchToAccounts(
    List<Account> validAccounts,
    Boolean isCreate
  ) {
    List<Account> accsToCreate = new List<Account>();
    for (Account c : validAccounts) {
      if (
        c.AccountNumber != null &&
        c.AccountNumber != '' &&
        companyNumberToUid.containsKey(c.AccountNumber.toLowerCase())
      ) {
        //COMPANY REG NUMBER MATCH
        System.debug(LoggingLevel.INFO, 'SCV MATCH: AccountNumber');
        if (duplicateRecordIdToRecord.containsKey(c.AccountSource__c)) {
          duplicateRecordIdToRecord.remove(c.AccountSource__c);
        }
        ScvResolutionResult result = new ScvResolutionResult(
          c.AccountSource__c, // source system record id
          companyNumberToUid.get(c.AccountNumber.toLowerCase()), // UID
          companyNumberToMasterCrmId.get(c.AccountNumber.toLowerCase()), // masterCrmId
          new List<ScvRecordError>()
        );
        //resolutionResults.add(result);
        childIdToResolutionResults.put(c.AccountSource__c, result);
      } else if (accountNameToUid.containsKey(c.Name.toLowerCase())) {
        System.debug(LoggingLevel.INFO, 'SCV MATCH: Name');
        //NAME MATCH
        if (duplicateRecordIdToRecord.containsKey(c.AccountSource__c)) {
          duplicateRecordIdToRecord.remove(c.AccountSource__c);
        }
        ScvResolutionResult result = new ScvResolutionResult(
          c.AccountSource__c, // source system record id
          accountNameToUid.get(c.Name.toLowerCase()), // UID
          accountNameToMasterCrmId.get(c.Name.toLowerCase()), // masterCrmId
          new List<ScvRecordError>()
        );
        //this.resolutionResults.add(result);
        this.childIdToResolutionResults.put(c.AccountSource__c, result);
      } else if (isCreate) {
        //NO MATCH => create new
        System.debug(LoggingLevel.INFO, 'SCV NO MATCH');
        c.Id = null; // Nullify the Id as creating a new account
        c.AccountSource__c = String.valueOf(this.sourceSystem); // Set AccountSource__c to actual source system value (E.g., 'BG')
        accsToCreate.add(c); //unmatched accounts
      }
    }
    return accsToCreate;
  }

  /**
   * The SObjectType that this matcher processes
   * @return The SObjectType
   */
  public SObjectType getSObjectType() {
    return Account.SObjectType;
  }

  /**
   * The request records identified as duplicates
   * @return The duplicate records
   */
  public List<Account> getDuplicateRecords() {
    return duplicateRecordIdToRecord.values();
  }

  /**
   * Setter for exisitng records to provide a match corpus of records
   * in duplicate management and test scenarios
   * @param existingRecords The records to set as existing records
   */
  public void setExistingRecords(List<SObject> existingRecords) {
    this.existingAccounts = existingRecords;
  }

  /**
   * Returns the records prepared for creation by the matching process
   * @return The records prepared for creation
   */
  public List<SObject> getRecordsToCreate() {
    return this.accountsToCreate;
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
