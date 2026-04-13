public with sharing class ScvUidResolutionServiceDev {
} /* {
  ScvRecordValidator validator;
  ScvRecordMatcher matcher;
  ScvRecordSelector selector;
  SObjectType sobjectType;
  ScvSourceSystem sourceSystem;
  private Map<String, ScvResolutionResult> childIdToResolutionResult {
    get {
      if (this.childIdToResolutionResult == null) {
        this.childIdToResolutionResult = new Map<String, ScvResolutionResult>();
      }
      return this.childIdToResolutionResult;
    }
    private set;
  }
  private Map<String, String> recordIdentifierToSourceId = new Map<String, Id>();
  @TestVisible
  private List<Database.SaveResult> saveResult;
  @TestVisible
  private List<SObject> createdRecords;
  private String recordIdentifierField;

  @SuppressWarnings('PMD.ExcessiveParameterList')
  public ScvUidResolutionServiceDev(
    ScvRecordValidator validator,
    ScvRecordMatcher matcher,
    ScvRecordSelector selector,
    ScvSourceSystem sourceSystem
  ) {
    this.validator = validator;
    this.sobjectType = validator.getSObjectType();
    this.recordIdentifierField = validator.getRecordIdentifierField();
    this.matcher = matcher;
    this.selector = selector;
    this.sourceSystem = sourceSystem;
  }

  public List<ScvResolutionResult> getResolvedUids(List<SObject> records) {
    //1. VALIDATION MODULE
    List<SObject> validRecords = validator.getValidRecords(records); // gets valid request records
    this.childIdToResolutionResult.putAll(
      validator.getChildIdToResolutionResults()
    );

    //1. MATCHING MODULE - get unmatched records
    matcher.processRecords(validRecords);
    List<SObject> recordsToCreate = matcher.getRecordsToCreate(); //unmatched records i.e., records to create in the db
    this.recordIdentifierToSourceId = matcher.getRecordIdentifierToSourceId(); //link between source system record id and record identifier value

    //2. CREATE UNMATCHED RECORDS
    System.debug('recordsToCreate.size(): ' + recordsToCreate.size());

    List<Database.SaveResult> saveResults = insertRecords(recordsToCreate); // dml

    //3. PROCESS CREATED RECORDS
    Set<Id> createdRecordIds = processSaveResults(
      saveResults,
      recordsToCreate,
      this.recordIdentifierField
    ); //processes the save result of dml, checking for any failures

    //4. RESOLVE UIDS FOR CREATED RECORDS
    List<SObject> createdRecords = selector.getCreatedRecords(createdRecordIds); // retrieves created records from db to get UIDs
    childIdToResolutionResult.putAll(
      resolveUidsForCreatedRecordsMap(
        createdRecords,
        this.recordIdentifierField
      )
    );

    //5. GET MATCHED RESOLUTION RESULTS
    /// check for any detected duplicates against SCV created records
    System.debug(
      'YYY: resolutionResults.size() before rematch: ' +
      this.childIdToResolutionResult.values().size()
    );
    List<SObject> duplicateRecords = matcher.getDuplicateRecords();
    if (duplicateRecords != null && !duplicateRecords.isEmpty()) {
      matcher.setExistingRecords(createdRecords);
      matcher.processRecords(duplicateRecords);
      matcher.getRecordsToCreate();
    }
    this.childIdToResolutionResult.putAll(
      matcher.getChildIdToResolutionResults()
    );
    System.debug(
      'YYY: resolutionResults.size() after rematch: ' +
      this.childIdToResolutionResult.values().size()
    );

    //5. UPSERT EXTERNAL ID RECORDS
    ScvExternalIdWriter extIdWriter = new ScvExternalIdWriter(
      this.sourceSystem,
      this.childIdToResolutionResult.values()
    );
    extIdWriter.processExternalIds(true);
    System.debug(
      'extIdWriter.externalIds.size(): ' + extIdWriter.externalIds.size()
    );

    //6. RETURN FINAL RESULTS
    return this.childIdToResolutionResult.values();
  }

  public Map<String, ScvResolutionResult> getChildIdToResolutionResult() {
    return this.childIdToResolutionResult;
  }

  //GENERIC UTILS
  private Map<String, ScvResolutionResult> resolveUidsForCreatedRecordsMap(
    List<SObject> createdRecords,
    String recordIdentifierField
  ) {
    Map<String, ScvResolutionResult> results = new Map<String, ScvResolutionResult>();
    for (SObject d : createdRecords) {
      String recordIdentifierValue = getRecordIdentifierValue(
        d,
        this.recordIdentifierField
      );
      String sourceId = recordIdentifierToSourceId.get(recordIdentifierValue);
      System.debug('*** recordIdentifierValue:' + recordIdentifierValue);
      System.debug('*** sourceId:' + sourceId);
      String sourceSystemId = recordIdentifierToSourceId.get(
        recordIdentifierValue
      );
      ScvResolutionResult result = new ScvResolutionResult(
        sourceSystemId, // source system record id
        (String) d.get('SCV_UID__c'), // UID
        d.Id, // masterCrmId
        new List<ScvRecordError>()
      );
      results.put(sourceSystemId, result); //success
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
        String childId = recordIdentifierToSourceId.get(
          getRecordIdentifierValue(
            recordsToCreate[i],
            this.recordIdentifierField
          )
        );
        ScvResolutionResult result = new ScvResolutionResult(
          childId, // source system record id
          '', // No UID as failure
          '', // No masterCrmId as failure
          ScvRecordError.parseErrors(saveResults[i].getErrors())
        );
        childIdToResolutionResult.put(childId, result); //failure
      }
    }
    return createdRecordIds;
  }

  private static String getRecordIdentifierValue(
    SObject record,
    String recordIdentifier
  ) {
    return ((String) record.get(recordIdentifier)).toLowerCase() ?? '';
  }

  //DML
  @TestVisible
  private List<Database.SaveResult> insertRecords(
    List<SObject> recordsToCreate
  ) {
    Database.DMLOptions dmlOptions = new Database.DMLOptions();
    dmlOptions.optAllOrNone = false;
    return this.saveResult ??
      Database.insert(recordsToCreate, dmlOptions, AccessLevel.USER_MODE);
  }
  //
}
*/
