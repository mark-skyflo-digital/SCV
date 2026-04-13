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

  public ScvAccountMatcher(ScvSourceSystem sourceSystem) {
    this.sourceSystem = sourceSystem;
  }

  public void processRecords(List<Account> validAccs) {
    // 1. Pre-process passed accounts for matching
    List<Account> preprocessedAccounts = preprocessAccounts(validAccs);

    // 2 Retrieve Accounts with matching names or company numbers to source Accounts
    List<Account> retrievedAccounts = getExistingAccounts(
      this.accountNameToSourceId.keySet(),
      this.companyNumberToSourceId.keySet()
    );

    // 3. Create maps to tie records together
    populateLinkages(retrievedAccounts);

    // 4. Perform match to existing accounts
    this.accountsToCreate = matchToAccounts(preprocessedAccounts, true);

    //check duplicate accounts for matches to existing accounts
    //NOTE: this only matches dupes to existing accounts, a two phase approach is needed to match dupes to newly created records
    if (duplicateRecordIdToRecord.size() > 0) {
      System.debug(
        'XXX duplicateRecordIdToRecord.values(): ' +
        duplicateRecordIdToRecord.values()
      );
      this.accountsToCreate.addAll(
        matchToAccounts(duplicateRecordIdToRecord.values(), false)
      );
    }
  }

  public Map<String, String> getRecordIdentifierToSourceId() {
    return this.accountNameToSourceId;
  }

  //UTILS
  @TestVisible
  private List<Account> preprocessAccounts(List<Account> passedAccounts) {
    List<Account> preprocessedAccounts = new List<Account>();
    for (Account a : passedAccounts) {
      if (accountNameToSourceId.containsKey(a.Name.toLowerCase())) {
        //Duplicate name handling
        duplicateRecordIdToRecord.put(a.AccountSource, a);
      } else if (
        companyNumberToSourceId.containsKey(a?.AccountNumber?.toLowerCase())
      ) {
        //Duplicate company registration number handling
        duplicateRecordIdToRecord.put(a.AccountSource, a);
      } else if (a?.AccountNumber != null && a?.AccountNumber != '') {
        this.companyNumberToSourceId.put(
          a.AccountNumber.toLowerCase(),
          a.AccountSource
        );
        this.accountNameToSourceId.put(a.Name.toLowerCase(), a.AccountSource);
        preprocessedAccounts.add(a);
      } else {
        this.accountNameToSourceId.put(a.Name.toLowerCase(), a.AccountSource);
        preprocessedAccounts.add(a);
      }
    }
    return preprocessedAccounts;
  }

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

  private List<Account> matchToAccounts(
    List<Account> validAccounts,
    Boolean isCreate
  ) {
    List<Account> accsToCreate = new List<Account>();
    for (Account c : validAccounts) {
      System.debug('*** c.Id:' + c.Id);
      System.debug('*** c.Name: ' + c.Name.toLowerCase());
      System.debug('*** c.AccountNumber: ' + c.AccountNumber);
      if (
        c.AccountNumber != null &&
        c.AccountNumber != '' &&
        companyNumberToUid.containsKey(c.AccountNumber.toLowerCase())
      ) {
        //COMPANY REG NUMBER MATCH
        System.debug('*** MATCH: AccountNumber');
        if (duplicateRecordIdToRecord.containsKey(c.AccountSource)) {
          duplicateRecordIdToRecord.remove(c.AccountSource);
        }
        ScvResolutionResult result = new ScvResolutionResult(
          c.AccountSource, // source system record id
          companyNumberToUid.get(c.AccountNumber.toLowerCase()), // UID
          companyNumberToMasterCrmId.get(c.AccountNumber.toLowerCase()), // masterCrmId
          new List<ScvRecordError>()
        );
        //resolutionResults.add(result);
        childIdToResolutionResults.put(c.AccountSource, result);
      } else if (accountNameToUid.containsKey(c.Name.toLowerCase())) {
        System.debug('*** MATCH: Name');
        //NAME MATCH
        if (duplicateRecordIdToRecord.containsKey(c.AccountSource)) {
          duplicateRecordIdToRecord.remove(c.AccountSource);
        }
        ScvResolutionResult result = new ScvResolutionResult(
          c.AccountSource, // source system record id
          accountNameToUid.get(c.Name.toLowerCase()), // UID
          accountNameToMasterCrmId.get(c.Name.toLowerCase()), // masterCrmId
          new List<ScvRecordError>()
        );
        //this.resolutionResults.add(result);
        this.childIdToResolutionResults.put(c.AccountSource, result);
      } else if (isCreate) {
        //NO MATCH => create new
        System.debug('*** NO MATCH');
        c.Id = null; // Nullify the Id as creating a new account
        c.AccountSource = String.valueOf(this.sourceSystem); // Set AccountSource to actual source system value (E.g., 'BG')
        accsToCreate.add(c); //unmatched accounts
      }
    }
    System.debug('*** accsToCreate: ' + accsToCreate);
    return accsToCreate;
  }
  public SObjectType getSObjectType() {
    return Account.SObjectType;
  }

  public List<Account> getDuplicateRecords() {
    return duplicateRecordIdToRecord.values();
  }

  public void setExistingRecords(List<SObject> existingRecords) {
    this.existingAccounts = existingRecords;
  }

  public List<SObject> getRecordsToCreate() {
    return this.accountsToCreate;
  }

  public List<ScvResolutionResult> getResolutionResults() {
    return this.childIdToResolutionResults.values();
  }

  public Map<String, ScvResolutionResult> getChildIdToResolutionResults() {
    return this.childIdToResolutionResults;
  }

  public ScvSourceSystem getSourceSystem() {
    return this.sourceSystem;
  }
}
