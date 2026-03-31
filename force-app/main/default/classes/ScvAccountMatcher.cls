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
  @TestVisible
  private List<Account> accountsToCreate = new List<Account>();
  @TestVisible
  private List<Account> existingAccounts;

  //RECORD LINKAGES
  @TestVisible
  private Map<String, Id> accountNameToSourceId = new Map<String, Id>();
  @TestVisible
  private Map<String, Id> companyNumberToSourceId = new Map<String, Id>();
  @TestVisible
  private Map<String, String> accountNameToUid = new Map<String, String>();
  @TestVisible
  private Map<String, String> accountNameToMasterCrmId = new Map<String, String>();
  @TestVisible
  private Map<String, String> companyNumberToUid = new Map<String, String>();
  @TestVisible
  private Map<String, String> companyNumberToMasterCrmId = new Map<String, String>();
  //

  public List<ScvResolutionResult> getResolutionResults() {
    return this.resolutionResults;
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
    this.accountsToCreate = matchToAccounts(preprocessedAccounts);
  }

  public Map<String, Id> getRecordIdentifierToSourceId() {
    return this.accountNameToSourceId;
  }

  //UTILS
  @TestVisible
  private List<Account> preprocessAccounts(List<Account> passedAccounts) {
    List<Account> preprocessedAccounts = new List<Account>();
    for (Account a : passedAccounts) {
      if (accountNameToSourceId.containsKey(a.Name.toLowerCase())) {
        //Duplicate names are not permitted in a single request
        this.resolutionResults.add(
          new ScvResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(ScvRecordError.Type.DUPE_ACC_NAME) // Custom error
          )
        );
      } else if (
        companyNumberToSourceId.containsKey(a?.AccountNumber?.toLowerCase())
      ) {
        //Duplicate company registration numbers are not permitted in a single request
        this.resolutionResults.add(
          new ScvResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(ScvRecordError.Type.DUPE_COMP_NUM) // Custom error
          )
        );
      } else if (a?.AccountNumber != null && a?.AccountNumber != '') {
        this.companyNumberToSourceId.put(a.AccountNumber.toLowerCase(), a.Id);
        this.accountNameToSourceId.put(a.Name.toLowerCase(), a.Id);
        preprocessedAccounts.add(a);
      } else {
        this.accountNameToSourceId.put(a.Name.toLowerCase(), a.Id);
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

  private List<Account> matchToAccounts(List<Account> validAccounts) {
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
        resolutionResults.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            companyNumberToUid.get(c.AccountNumber.toLowerCase()), // UID
            companyNumberToMasterCrmId.get(c.AccountNumber.toLowerCase()), // masterCrmId
            new List<ScvRecordError>()
          )
        );
      } else if (accountNameToUid.containsKey(c.Name.toLowerCase())) {
        System.debug('*** MATCH: Name');
        //NAME MATCH
        resolutionResults.add(
          new ScvResolutionResult(
            c.Id, // source system record id
            accountNameToUid.get(c.Name.toLowerCase()), // UID
            accountNameToMasterCrmId.get(c.Name.toLowerCase()), // masterCrmId
            new List<ScvRecordError>()
          )
        );
      } else {
        //NO MATCH => create new
        System.debug('*** NO MATCH');
        c.Id = null; // nullify the Id as creating a new account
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
    return new List<Account>();
  }

  public void setExistingRecords(List<SObject> existingRecords) {
    this.existingAccounts = existingRecords;
  }

  public List<SObject> getRecordsToCreate() {
    return this.accountsToCreate;
  }
}
