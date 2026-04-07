public with sharing class ScvExternalIdWriter {
  private List<ScvResolutionResult> resResults;
  @TestVisible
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

  public ScvExternalIdWriter(
    ScvSourceSystem sourceSystem,
    List<ScvResolutionResult> resResults
  ) {
    this.sourceSystem = sourceSystem;
    this.resResults = resResults;
  }

  public void processExternalIds(Boolean doUpsert) {
    this.externalIds = createExternalIds();

    if (doUpsert) {
      upsertResults = writeExternalIds();
    }
  }

  @TestVisible
  private List<External_ID__c> createExternalIds() {
    System.debug(this.resResults);
    List<External_ID__c> results = new List<External_ID__c>();
    for (ScvResolutionResult resResult : this.resResults) {
      if (!resResult.recordErrors.isEmpty()) {
        continue; //skip error results
      }
      Id masterCrmId = resResult.masterCrmId;
      String sobjectTypeStr = masterCrmId.getSobjectType().toString();
      External_ID__c extId = new External_ID__c();
      extId.Ext_ID__c = resResult.Id;
      System.debug('*** resResult.masterCrmId: ' + resResult.masterCrmId);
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
