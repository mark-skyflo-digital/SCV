public with sharing class ScvAccountSelector implements ScvRecordSelector {
  @TestVisible
  private List<Account> createdRecords;

  public List<Account> getCreatedRecords(Set<Id> createdRecordIds) {
    return this.createdRecords ??
      [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id IN :createdRecordIds
        WITH USER_MODE
      ];
  }

  public SObjectType getSObjectType() {
    return Account.SObjectType;
  }
}
