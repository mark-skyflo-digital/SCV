public with sharing class ScvExternalIdWriter {
  private SObjectType sobjectType;
  private List<ScvResolutionResult> resResults;
  @TestVisible
  private List<External_ID__c> externalIds {
    get {
      if (externalIds == null) {
        externalIds = new List<External_ID__c>();
      }
      return externalIds;
    }
    set;
  }
  private List<Database.UpsertResult> upsertResults;
  private string sourceSystem;

  public ScvExternalIdWriter(
    SObjectType sobjectType,
    List<ScvResolutionResult> resResults,
    String sourceSystem
  ) {
    this.sobjectType = sobjectType;
    this.resResults = resResults;
    this.sourceSystem = sourceSystem;
  }

  public void processExternalIds(Boolean doUpsert) {
    switch on sobjectType.toString() {
      when 'Account' {
        externalIds = createAccountExternalIds();
      }
      when else {
      }
    }

    if (doUpsert) {
      upsertResults = writeExternalIds();
    }
  }

  @TestVisible
  private List<External_ID__c> createAccountExternalIds() {
    System.debug(this.resResults);
    List<External_ID__c> results = new List<External_ID__c>();
    for (ScvResolutionResult resResult : this.resResults) {
      External_ID__c extId = new External_ID__c(
        Ext_ID__c = resResult.Id,
        Account__c = resResult.masterCrmId,
        External_System__c = this.sourceSystem,
        Account_Composite_Key__c = getCompositeKey(resResult)
      );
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
      new List<string>{ resResult.masterCrmId, resResult.Id, this.sourceSystem }
    );
    return result;
  }
}
