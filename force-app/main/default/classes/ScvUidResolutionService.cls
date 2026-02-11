global class ScvUidResolutionService {
  private List<ResolutionResult> resolutionResult {
    get {
      if (this.resolutionResult == null) {
        this.resolutionResult = new List<ResolutionResult>();
      }
      return this.resolutionResult;
    }
    private set;
  }
  private Map<String, Id> accountNameToSourceId = new Map<String, Id>();
  @TestVisible
  private List<Account> existingAccounts;
  @TestVisible
  private List<Database.SaveResult> saveResult;
  @TestVisible
  private List<Account> createdAccounts;
  @TestVisible
  private static final String NO_ACC_NAME_ERR = 'No Account Name supplied';
  @TestVisible
  private static final String DUPE_ACC_NAME_ERR = 'Duplicate Account Name supplied';
  private static final Map<String, String> CUSTOM_ERROR_CODE_TO_MSG = new Map<String, String>{
    'DUPE_ACC_NAME' => DUPE_ACC_NAME_ERR,
    'NO_ACC_NAME' => NO_ACC_NAME_ERR
  };

  public List<ResolutionResult> getResolvedAccountUids(List<Account> accs) {
    //List<ScvUidResolutionResult> result = new List<ScvUidResolutionResult>();
    List<Account> validAccs = getValidAccounts(accs); //do initial record validations
    System.debug('10. Valid Accounts: ' + validAccs);

    //1. Attempt to match existing accounts
    // - retrieve Accounts with matching names to source Accounts, create a map of name to Uid
    List<Account> retrievedAccounts = getExistingAccounts(
      this.accountNameToSourceId.keySet()
    );

    System.debug('20. retrievedAccounts: ' + retrievedAccounts);

    //Initial population of matched accounts
    Map<String, String> accNameToUid = new Map<String, String>();
    Map<String, String> accNameToMasterCrmId = new Map<String, String>();
    Map<String, String> companyNumberToUid = new Map<String, String>();
    Map<String, String> companyNumberToMasterCrmId = new Map<String, String>();

    for (Account b : retrievedAccounts) {
      if (
        b.AccountNumber != null &&
        companyNumberToUid.containsKey(b.AccountNumber)
      ) {
        continue; //duplicate company number
      } else if (accNameToUid.containsKey(b.Name)) {
        continue; //dupicate name
      } else if (b.AccountNumber != null) {
        companyNumberToUid.put(b.AccountNumber, b.SCV_UID__c);
        companyNumberToMasterCrmId.put(b.AccountNumber, b.Id);
      }
      accNameToUid.put(b.Name, b.SCV_UID__c);
      accNameToMasterCrmId.put(b.Name, b.Id);
    }

    //attempt match to an existing accounts
    List<Account> accountsToCreate = new List<Account>();
    for (Account c : validAccs) {
      if (accNameToUid.containsKey(c.Name)) {
        resolutionResult.add(
          new ResolutionResult(
            c.Id, // source system record id
            accNameToUid.get(c.Name), // UID
            accNameToMasterCrmId.get(c.Name), // masterCrmId
            new List<ScvRecordError>()
          )
        ); //success
      } else {
        //Unable to match, so create new
        //c.Source_System_Id__c = c.Id;
        c.Id = null; // nullify the Id as creating a new account
        accountsToCreate.add(c); //unmatched accounts
      }
    }

    //2. Attempt to create unmatched Accounts
    List<Database.SaveResult> saveResults = getSaveResults(accountsToCreate);

    // - iterate through results and create results
    Set<Id> createdAccountIds = new Set<Id>();
    for (Integer i = 0; i < saveResults.size(); i++) {
      if (saveResults[i].isSuccess()) {
        createdAccountIds.add(saveResults[i].getId());
      } else {
        // 2b. For creation failures, create a failure result
        //  - the order of the insert list and the save results are maintained
        //-- see https://developer.salesforce.com/docs/atlas.en-us.258.0.apexref.meta/apexref/apex_methods_system_database_saveresult.htm
        resolutionResult.add(
          new ResolutionResult(
            accountNameToSourceId.get(accountsToCreate[i].Name), // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            parseErrors(saveResults[i].getErrors())
          )
        ); //failure
      }
    }

    // 3. Retrieve UIDs for created accounts
    List<Account> createdAccounts = getCreatedAccounts(createdAccountIds);
    for (Account d : createdAccounts) {
      resolutionResult.add(
        new ResolutionResult(
          accountNameToSourceId.get(d.Name), // source system record id
          d.SCV_UID__c, // UID
          d.Id, // masterCrmId
          new List<ScvRecordError>()
        )
      ); //success
    }
    System.debug('this.resolutionResult: ' + this.resolutionResult);
    return this.resolutionResult;
  }

  //UTILS
  @TestVisible
  private List<Account> getValidAccounts(List<Account> passedAccounts) {
    List<Account> validAccs = new List<Account>();

    for (Account a : passedAccounts) {
      if (a.Name == null || a.Name == '') {
        //If no name is supplied, then we can't resolve the UID
        this.resolutionResult.add(
          new ResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            parseErrors('NO_ACC_NAME', new List<String>{ 'Name' }) // Custom error
          )
        );
        continue;
      }
      if (a.Id == null) {
        continue; //we can't tie this failure back to a specific record
        //TODO - decide if a generic error should be created
      }
      if (accountNameToSourceId.containsKey(a.Name)) {
        //Duplicate names are not permitted in a single request
        this.resolutionResult.add(
          new ResolutionResult(
            a.Id, // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            parseErrors('DUPE_ACC_NAME') // Custom error
          )
        );
        continue;
      }
      //TODO - duplicate company numbers
      this.accountNameToSourceId.put(a.Name, a.Id);
      validAccs.add(a);
    }

    return validAccs;
  }

  @TestVisible
  private List<Account> getExistingAccounts(Set<String> accountNamesToSearch) {
    //TODO - ORDER BY LastModifiedDate DESC needs to be confirmed as the method for sorting multiple matches
    return this.existingAccounts ??
      [
        SELECT Id, Name, SCV_UID__c
        FROM Account
        WHERE SCV_UID__c != NULL AND Name IN :accountNamesToSearch
        ORDER BY LastModifiedDate DESC
      ];
  }

  @TestVisible
  private List<Account> getExistingAccounts(
    Set<String> accountNamesToSearch,
    Set<String> companyNumbersToSearch
  ) {
    //TODO - ORDER BY LastModifiedDate DESC needs to be confirmed as the method for sorting multiple matches
    return this.existingAccounts ??
      [
        SELECT Id, Name, SCV_UID__c
        FROM Account
        WHERE
          SCV_UID__c != NULL
          AND (AccountNumber IN :companyNumbersToSearch
          OR Name IN :accountNamesToSearch)
        ORDER BY LastModifiedDate DESC
      ];
  }

  @TestVisible
  private List<Account> getCreatedAccounts(Set<Id> createdAccountIds) {
    return this.createdAccounts ??
      [
        SELECT Id, Name, SCV_UID__c
        FROM Account
        WHERE Id IN :createdAccountIds
      ];
  }
  //

  //DML
  @TestVisible
  private List<Database.SaveResult> getSaveResults(
    List<Account> accountsToCreate
  ) {
    Database.DMLOptions dmlOptions = new Database.DMLOptions();
    dmlOptions.optAllOrNone = false;
    return this.saveResult ??
      Database.insert(accountsToCreate, dmlOptions, AccessLevel.USER_MODE);
  }
  //

  //ERROR PARSING
  @TestVisible
  private List<ScvRecordError> parseErrors(List<Database.Error> errors) {
    List<ScvRecordError> parsedErrors = new List<ScvRecordError>();
    for (Database.Error error : errors) {
      parsedErrors.add(
        new ScvRecordError(
          error.getMessage(),
          String.valueOf(error.getStatusCode()),
          error.getFields()
        )
      );
    }
    return parsedErrors;
  }

  private List<ScvRecordError> parseErrors(String customErrorCode) {
    return new List<ScvRecordError>{
      new ScvRecordError(
        CUSTOM_ERROR_CODE_TO_MSG.get(customErrorCode),
        customErrorCode,
        new List<String>()
      )
    };
  }

  private List<ScvRecordError> parseErrors(
    String customErrorCode,
    List<String> errorFields
  ) {
    return new List<ScvRecordError>{
      new ScvRecordError(
        CUSTOM_ERROR_CODE_TO_MSG.get(customErrorCode),
        customErrorCode,
        errorFields
      )
    };
  }

  //CANONICAL RESOLUTION RESULT
  global class ResolutionResult {
    public String Id { get; private set; }
    public String resolvedRecordUid { get; private set; }
    public String masterCrmId { get; private set; }
    public List<ScvRecordError> recordErrors { get; private set; }

    public ResolutionResult(
      String Id,
      String resolvedRecordUid,
      String masterCrmId,
      List<ScvRecordError> recordErrors
    ) {
      this.Id = Id;
      this.resolvedRecordUid = resolvedRecordUid;
      this.masterCrmId = masterCrmId;
      this.recordErrors = recordErrors;
    }
  }
  //
}
