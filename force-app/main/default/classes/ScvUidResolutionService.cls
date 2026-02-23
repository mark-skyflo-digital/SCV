public with sharing class ScvUidResolutionService {
  ScvRecordValidator validator;
  ScvRecordMatcher matcher;
  ScvRecordSelector selector;
  SObjectType sobjectType;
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
  private static final string RECORD_IDENTIFIER_CONTACT = 'Email';

  public ScvUidResolutionService(
    ScvRecordValidator validator,
    ScvRecordMatcher matcher,
    ScvRecordSelector selector
  ) {
    this.validator = validator;
    this.sobjectType = validator.getSObjectType();
    this.matcher = matcher;
    this.selector = selector;
  }

  //LEGACY CONSTRUCTOR
  public ScvUidResolutionService(
    ScvRecordValidator validator,
    ScvRecordMatcher matcher
  ) {
    this.validator = validator;
    this.sobjectType = validator.getSObjectType();
    this.matcher = matcher;
  }
  //

  //LEGACY SERVICE
  public List<ScvResolutionResult> getResolvedAccountUids(
    List<Account> records
  ) {
    //1. VALIDATION MODULE
    List<Account> validRecords = validator.getValidRecords(records);
    this.resolutionResult.addAll(validator.getResolutionResults());

    //1. MATCHING MODULE
    List<Account> recordsToCreate = matcher.getRecordsToCreate(validRecords); //unmatched records
    resolutionResult.addAll(matcher.getResolutionResults()); //matched records
    this.recordIdentifierToSourceId = matcher.getRecordIdentifierToSourceId();

    //2. CREATE UNMATCHED RECORDS
    List<Database.SaveResult> saveResults = insertRecords(recordsToCreate);

    //3. PROCESS CREATED RECORDS
    Set<Id> createdRecordIds = processSaveResults(
      saveResults,
      recordsToCreate,
      RECORD_IDENTIFIER_ACCOUNT
    );

    //4. RESOLVE UIDS FOR CREATED RECORDS
    List<Account> createdRecords = getCreatedAccounts(createdRecordIds); // retrieves created accounts from db
    resolutionResult.addAll(
      resolveUidsForCreatedRecords(createdRecords, RECORD_IDENTIFIER_ACCOUNT)
    );

    //5. RETURN FINAL RESULTS
    return this.resolutionResult;
  }

  public List<ScvResolutionResult> getResolvedUids(List<SObject> records) {
    //1. VALIDATION MODULE
    List<SObject> validRecords = validator.getValidRecords(records);
    this.resolutionResult.addAll(validator.getResolutionResults());

    //1. MATCHING MODULE
    List<SObject> recordsToCreate = matcher.getRecordsToCreate(validRecords); //unmatched records
    resolutionResult.addAll(matcher.getResolutionResults()); //matched records
    this.recordIdentifierToSourceId = matcher.getRecordIdentifierToSourceId();

    //2. CREATE UNMATCHED RECORDS
    List<Database.SaveResult> saveResults = insertRecords(recordsToCreate);

    //3. PROCESS CREATED RECORDS
    String recordIdentifier = getRecordIdentifier();
    Set<Id> createdRecordIds = processSaveResults(
      saveResults,
      recordsToCreate,
      recordIdentifier
    );

    //4. RESOLVE UIDS FOR CREATED RECORDS
    List<SObject> createdRecords = selector.getCreatedRecords(createdRecordIds); // retrieves created records from db
    resolutionResult.addAll(
      resolveUidsForCreatedRecords(createdRecords, recordIdentifier)
    );

    //5. RETURN FINAL RESULTS
    return this.resolutionResult;
  }

  //GENERIC UTILS
  private string getRecordIdentifier() {
    String result = '';
    if (sobjectType == Account.SObjectType) {
      result = RECORD_IDENTIFIER_ACCOUNT;
    } else if (sobjectType == Contact.SObjectType) {
      result = RECORD_IDENTIFIER_CONTACT;
    }
    return result;
  }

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

  private List<SObject> getCreatedRecords(Set<Id> createdRecordIds) {
    List<SObject> result = new List<SObject>();
    if (this.sobjectType == Account.SObjectType) {
      result = getCreatedAccounts(createdRecordIds);
    } else if (this.sobjectType == Contact.getSObjectType()) {
      result = getCreatedContacts(createdRecordIds);
    }
    return result;
  }
  //

  //OBJECT-SPECIFIC METHODS
  @TestVisible
  private List<Contact> getCreatedContacts(Set<Id> createdRecordIds) {
    return (List<Contact>) this.createdRecords ??
      [
        SELECT Id, Email, SCV_UID__c
        FROM Contact
        WHERE Id IN :createdRecordIds
        WITH USER_MODE
      ];
  }

  @TestVisible
  private List<Account> getCreatedAccounts(Set<Id> createdRecordIds) {
    return (List<Account>) this.createdRecords ??
      [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id IN :createdRecordIds
        WITH USER_MODE
      ];
  }
  //

  //DML
  @TestVisible
  private List<Database.SaveResult> insertRecords(
    List<Account> recordsToCreate
  ) {
    Database.DMLOptions dmlOptions = new Database.DMLOptions();
    dmlOptions.optAllOrNone = false;
    return this.saveResult ??
      Database.insert(recordsToCreate, dmlOptions, AccessLevel.USER_MODE);
  }
  //
}
