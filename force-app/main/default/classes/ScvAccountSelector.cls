/**
 * Provides separation between underlying database and rest of implementation,
 * allowing tests to run fully in memory (if desired). It runs with sharing,
 * so depends on a running user with the correct SCV permissions.
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public with sharing class ScvAccountSelector implements ScvRecordSelector {
  @TestVisible
  private List<Account> createdRecords;

  /**
   * Returns the database records matched to supplied record ids or the supplied.
   * It runs in USER_MODE, so depends on a running user with the correct SCV permissions.
   * `createdRecords` if provided
   * @param createdRecordIds
   * @return  `List<Account>`
   */
  public List<Account> getCreatedRecords(Set<Id> createdRecordIds) {
    return this.createdRecords ??
      [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id IN :createdRecordIds
        WITH USER_MODE
      ];
  }

  /**
   * The SObjectType that this selector processes
   * @return The SObjectType
   */
  public SObjectType getSObjectType() {
    return Account.SObjectType;
  }
}
