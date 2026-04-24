/**
 * Creates and writes External_Id__c records for SCV match/no-match resolution results
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public with sharing class ScvExternalIdWriter {
  private List<ScvResolutionResult> resResults;
  /**
   * The External Id records created for the resolution results
   */
  public List<External_ID__c> externalIds {
    get {
      if (externalIds == null) {
        externalIds = new List<External_ID__c>();
      }
      return externalIds;
    }
    set;
  }
  private List<Database.UpsertResult> upsertResults;
  private ScvSourceSystem sourceSystem;

  /**
   * Creates a ext id writer
   * @param sourceSystem The SCV source system for the current request
   * @param resResults Resolution results
   */
  public ScvExternalIdWriter(
    ScvSourceSystem sourceSystem,
    List<ScvResolutionResult> resResults
  ) {
    this.sourceSystem = sourceSystem;
    this.resResults = resResults;
  }

  /**
   * External Id processing to create and then insert Ext Id records
   * for all non-error resolution results
   * @param doUpsert Control to peform DML
   */
  @SuppressWarnings(
    'PMD.AvoidBooleanMethodParameters'
  ) //Justification: required
  public void processExternalIds(Boolean doUpsert) {
    this.externalIds = createExternalIds();

    if (doUpsert) {
      upsertResults = writeExternalIds();
    }
  }

  @TestVisible
  private List<External_ID__c> createExternalIds() {
    List<External_ID__c> results = new List<External_ID__c>();
    for (ScvResolutionResult resResult : this.resResults) {
      if (!resResult.recordErrors.isEmpty()) {
        continue; //skip error results
      }
      Id masterCrmId = resResult.masterCrmId;
      String sobjectTypeStr = masterCrmId.getSobjectType().toString();
      External_ID__c extId = new External_ID__c();
      extId.Ext_ID__c = resResult.Id;
      extId.External_System__c = String.valueOf(this.sourceSystem);

      String compositeKey = getCompositeKey(resResult);
      switch on sobjectTypeStr {
        when 'Account' {
          extId.Account__c = masterCrmId;
          extId.Account_Composite_Key__c = compositeKey;
        }
        when 'Contact' {
          extId.Contact__c = masterCrmId;
          extId.Contact_Composite_Key__c = compositeKey;
        }
      }
      results.add(extId);
    }
    return results;
  }

  @TestVisible
  private List<Database.UpsertResult> writeExternalIds() {
    List<Database.UpsertResult> results = new List<Database.UpsertResult>();

    results = Database.upsert(
      this.externalIds,
      External_ID__c.Ext_Id__c,
      false
    );

    return results;
  }

  @TestVisible
  private string getCompositeKey(ScvResolutionResult resResult) {
    String result = String.format(
      '{0}_{1}_{2}',
      new List<string>{
        resResult.masterCrmId,
        resResult.Id,
        String.valueOf(this.sourceSystem)
      }
    );
    return result;
  }
}
