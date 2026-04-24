/**
 * SCV UID resolution services
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public with sharing class ScvUidResolutionService {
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

  /**
   * Creates a UID resolution service
   * @param validator Validator appropriate to the request SObject type
   * @param matcher Matcher appropriate to the request SObject type
   * @param selector Selector appropriate to the request SObject type
   */
  @SuppressWarnings('PMD.ExcessiveParameterList')
  public ScvUidResolutionService(
    ScvRecordValidator validator,
    ScvRecordMatcher matcher,
    ScvRecordSelector selector
  ) {
    this.validator = validator;
    this.sobjectType = validator.getSObjectType();
    this.recordIdentifierField = validator.getRecordIdentifierField();
    this.matcher = matcher;
    this.selector = selector;
    this.sourceSystem = matcher.getSourceSystem();
  }

  /**
   * Creates cannical resolution results from canonical request records
   * @param records Canonical request records
   * @return Canonical UID resolution results
   */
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
    List<SObject> duplicateRecords = matcher.getDuplicateRecords();
    if (duplicateRecords != null && !duplicateRecords.isEmpty()) {
      matcher.setExistingRecords(createdRecords);
      matcher.processRecords(duplicateRecords);
      matcher.getRecordsToCreate();
    }
    this.childIdToResolutionResult.putAll(
      matcher.getChildIdToResolutionResults()
    );

    //5. UPSERT EXTERNAL ID RECORDS
    ScvExternalIdWriter extIdWriter = new ScvExternalIdWriter(
      this.sourceSystem,
      this.childIdToResolutionResult.values()
    );
    extIdWriter.processExternalIds(true);

    //6. RETURN FINAL RESULTS
    return this.childIdToResolutionResult.values();
  }

  /**
   * Provides the resolution results (matches or terminal result request records)
   * @return Resolution results organisaed by child record Id => resolution result
   */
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
