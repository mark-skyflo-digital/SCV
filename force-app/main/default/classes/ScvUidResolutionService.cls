public with sharing class ScvUidResolutionService {
  ScvRecordValidator validator;
  ScvRecordMatcher matcher;
  @TestVisible
  private List<ScvResolutionResult> resolutionResult {
    get {
      if (this.resolutionResult == null) {
        this.resolutionResult = new List<ScvResolutionResult>();
      }
      return this.resolutionResult;
    }
    private set;
  }
  private Map<String, Id> recordIdentifierToSourceId = new Map<String, Id>();
  @TestVisible
  private List<Database.SaveResult> saveResult;
  @TestVisible
  private List<SObject> createdRecords;
  private static final string RECORD_IDENTIFIER_ACCOUNT = 'Name';

  public ScvUidResolutionService(
    ScvRecordValidator validator,
    ScvRecordMatcher matcher
  ) {
    this.validator = validator;
    this.matcher = matcher;
  }

  public List<ScvResolutionResult> getResolvedAccountUids(List<Account> accs) {
    //1. VALIDATION MODULE
    List<Account> validAccs = validator.getValidRecords(accs);
    this.resolutionResult.addAll(validator.getResolutionResults());

    //1. MATCHING MODULE
    List<Account> accountsToCreate = matcher.getRecordsToCreate(validAccs); //unmatched records
    resolutionResult.addAll(matcher.getResolutionResults()); //matched records
    this.recordIdentifierToSourceId = matcher.getRecordIdentifierToSourceId();

    //2. CREATE UNMATCHED RECORDS
    List<Database.SaveResult> saveResults = insertRecords(accountsToCreate);

    //3. PROCESS CREATED RECORDS
    Set<Id> createdAccountIds = processSaveResults(
      saveResults,
      accountsToCreate,
      RECORD_IDENTIFIER_ACCOUNT
    );

    //4. RESOLVE UIDS FOR CREATED RECORDS
    List<Account> createdAccounts = getCreatedAccounts(createdAccountIds); // retrieves created accounts from db
    resolutionResult.addAll(
      resolveUidsForCreatedRecords(createdAccounts, RECORD_IDENTIFIER_ACCOUNT)
    );

    //5. RETURN FINAL RESULTS
    return this.resolutionResult;
  }

  //GENERIC UTILS
  private List<ScvResolutionResult> resolveUidsForCreatedRecords(
    List<SObject> createdRecords,
    String recordIdentifierField
  ) {
    List<ScvResolutionResult> results = new List<ScvResolutionResult>();
    for (SObject d : createdRecords) {
      String identfierValue = (String) d.get(recordIdentifierField);
      String sourceId = recordIdentifierToSourceId.get(identfierValue);
      System.debug('*** identfierValue:' + identfierValue);
      System.debug('*** sourceId:' + sourceId);

      resolutionResult.add(
        new ScvResolutionResult(
          recordIdentifierToSourceId.get((String) d.get(recordIdentifierField)), // source system record id
          (String) d.get('SCV_UID__c'), // UID
          d.Id, // masterCrmId
          new List<ScvRecordError>()
        )
      ); //success
    }
    return results;
  }

  @TestVisible
  private Set<Id> processSaveResults(
    List<Database.SaveResult> saveResults,
    List<SObject> recordsToCreate,
    String recordIdentifierField
  ) {
    // - iterate through save results and create resolution results
    Set<Id> createdRecordIds = new Set<Id>();
    for (Integer i = 0; i < saveResults.size(); i++) {
      if (saveResults[i].isSuccess()) {
        System.debug('*** Create record success');
        createdRecordIds.add(saveResults[i].getId());
      } else {
        // 2b. For creation failures, create a failure result
        //  - the order of the insert list and the save results are maintained
        //-- see https://developer.salesforce.com/docs/atlas.en-us.258.0.apexref.meta/apexref/apex_methods_system_database_saveresult.htm
        resolutionResult.add(
          new ScvResolutionResult(
            recordIdentifierToSourceId.get(
              (String) recordsToCreate[i].get(recordIdentifierField)
            ), // source system record id
            '', // No UID as failure
            '', // No masterCrmId as failure
            ScvRecordError.parseErrors(saveResults[i].getErrors())
          )
        ); //failure
      }
    }
    return createdRecordIds;
  }
  //

  //OBJECT-SPECIFIC METHODS
  @TestVisible
  private List<Account> getCreatedAccounts(Set<Id> createdAccountIds) {
    return (List<Account>) this.createdRecords ??
      [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id IN :createdAccountIds
        WITH USER_MODE
      ];
  }
  //

  //DML
  @TestVisible
  private List<Database.SaveResult> insertRecords(
    List<Account> accountsToCreate
  ) {
    Database.DMLOptions dmlOptions = new Database.DMLOptions();
    dmlOptions.optAllOrNone = false;
    return this.saveResult ??
      Database.insert(accountsToCreate, dmlOptions, AccessLevel.USER_MODE);
  }
  //
}
