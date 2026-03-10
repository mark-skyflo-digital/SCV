public with sharing class ScvContactSelector implements ScvRecordSelector {
  @TestVisible
  private List<Contact> createdRecords;

  public List<Contact> getCreatedRecords(Set<Id> createdRecordIds) {
    return this.createdRecords ??
      [
        SELECT Id, Email, Email__c, SCV_UID__c
        FROM Contact
        WHERE Id IN :createdRecordIds
        WITH USER_MODE
      ];
  }

  public SObjectType getSObjectType() {
    return Contact.SObjectType;
  }
}
