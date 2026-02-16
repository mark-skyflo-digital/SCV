public with sharing class ScvAccountMatcher implements ScvRecordMatcher {
  private List<ScvResolutionResult> resolutionResults {
    get {
      if (this.resolutionResults == null) {
        this.resolutionResults = new List<ScvResolutionResult>();
      }
      return this.resolutionResults;
    }
    set;
  }
  private List<Account> accountsToCreate = new List<Account>();
  @TestVisible
  private List<Account> existingAccounts;

  //RECORD LINKAGES
  @TestVisible
  private Map<String, Id> accountNameToSourceId = new Map<String, Id>();
  // 1.a preprocessAccounts(), 1.b getExistingAccounts(),
  // 3. processSaveResults(), 4. resolveUidsForCreatedAccounts()
  @TestVisible
  private Map<String, Id> companyNumberToSourceId = new Map<String, Id>();
  // 1.a preprocessedAccounts(), 1.b getExistingAccounts()
  //
  @TestVisible
  private Map<String, String> accountNameToUid = new Map<String, String>();
  // 1.c populateLinkages(), 1.d matchToAccounts()
  //
  @TestVisible
  private Map<String, String> accountNameToMasterCrmId = new Map<String, String>();
  // 1.c populateLinkages(), 1.d matchToAccounts()
  //
  @TestVisible
  private Map<String, String> companyNumberToUid = new Map<String, String>();
  // 1.c populateLinkages(), 1.d matchToAccounts()
  //
  @TestVisible
  private Map<String, String> companyNumberToMasterCrmId = new Map<String, String>();
  // 1.c populateLinkages(), 1.d matchToAccounts()

  public List<ScvResolutionResult> getResolutionResults() {
    return this.resolutionResults;
  }

  public List<Account> getRecordsToCreate(List<Account> validAccs) {
    runMatching(validAccs);
    return this.accountsToCreate;
  }

  public Map<String, Id> getRecordIdentifierToSourceId() {
    return this.accountNameToSourceId;
  }

  private void runMatching(List<Account> validAccs) {
    //1. ATTEMPT MATCH ON EXISTING RECORDS - MATCHING MODULE
    /// 1.a pre-process passed accounts for matching
    List<Account> preprocessedAccounts = preprocessAccounts(validAccs);
    ///populates:
    //// companyNumberToSourceId
    //// accountNameToSourceId

    /// 1.b - retrieve Accounts with matching names or company numbers to source Accounts
    List<Account> retrievedAccounts = getExistingAccounts(
      this.accountNameToSourceId.keySet(),
      this.companyNumberToSourceId.keySet()
    );

    /// 1.c Create maps to tie records together
    populateLinkages(retrievedAccounts);

    /// 1.d Perform match to existing accounts
    this.accountsToCreate = matchToAccounts(preprocessedAccounts);
  }

  //UTILS
  @TestVisible
  private List<Account> preprocessAccounts(List<Account> passedAccounts) {
    List<Account> preprocessedAccounts = new List<Account>();
    for (Account a : passedAccounts) {
      if (accountNameToSourceId.containsKey(a.Name)) {
        //Duplicate names are not permitted in a single request
        this.resolutionResults.add(
          new ScvResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(ScvRecordError.Type.DUPE_ACC_NAME) // Custom error
          )
        );
      } else if (companyNumberToSourceId.containsKey(a.AccountNumber)) {
        //Duplicate company registration numbers are not permitted in a single request
        this.resolutionResults.add(
          new ScvResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(ScvRecordError.Type.DUPE_COMP_NUM) // Custom error
          )
        );
      } else if (a?.AccountNumber != null) {
        this.companyNumberToSourceId.put(a.AccountNumber, a.Id);
        preprocessedAccounts.add(a);
      } else {
        this.accountNameToSourceId.put(a.Name, a.Id);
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
        ORDER BY LastModifiedDate DESC
      ];
  }

  @TestVisible
  private void populateLinkages(List<Account> retrievedAccounts) {
    for (Account b : retrievedAccounts) {
      if (
        b.AccountNumber != null &&
        companyNumberToUid.containsKey(b.AccountNumber)
      ) {
        continue; //duplicate Account.AccountNumber in retrieved accounts
      } else if (accountNameToUid.containsKey(b.Name)) {
        continue; //dupicate Account.Name in retrieved accounts
      } else if (b.AccountNumber != null) {
        companyNumberToUid.put(b.AccountNumber, b.SCV_UID__c);
        companyNumberToMasterCrmId.put(b.AccountNumber, b.Id);
      }
      accountNameToUid.put(b.Name, b.SCV_UID__c);
      accountNameToMasterCrmId.put(b.Name, b.Id);
    }
  }

  private List<Account> matchToAccounts(List<Account> validAccounts) {
    List<Account> accsToCreate = new List<Account>();
    for (Account c : validAccounts) {
      System.debug('*** c.Id:' + c.Id);
      if (
        c.AccountNumber != null &&
        c.AccountNumber != '' &&
        companyNumberToUid.containsKey(c.AccountNumber)
      ) {
        //COMPANY REG NUMBER MATCH
        resolutionResults.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            companyNumberToUid.get(c.AccountNumber), // UID
            companyNumberToMasterCrmId.get(c.AccountNumber), // masterCrmId
            new List<ScvRecordError>()
          )
        );
      } else if (accountNameToUid.containsKey(c.Name)) {
        //NAME MATCH
        resolutionResults.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            accountNameToUid.get(c.Name), // UID
            accountNameToMasterCrmId.get(c.Name), // masterCrmId
            new List<ScvRecordError>()
          )
        );
      } else {
        //NO MATCH => create new
        c.Id = null; // nullify the Id as creating a new account
        accsToCreate.add(c); //unmatched accounts
      }
    }
    System.debug('*** accsToCreate: ' + accsToCreate);
    return accsToCreate;
  }
}
