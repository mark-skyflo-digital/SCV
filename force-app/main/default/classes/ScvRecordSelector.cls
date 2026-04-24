/**
 * Provides a contract for record selectors
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public interface ScvRecordSelector {
  /**
   * Returns the database records matched to supplied record ids or the supplied.
   * It runs in USER_MODE, so depends on a running user with the correct SCV permissions.
   * `createdRecords` if provided
   * @param createdRecordIds
   * @return  `List<Account>`
   */
  List<SObject> getCreatedRecords(Set<Id> createdRecordIds);
  /**
   * The SObjectType that this selector processes
   * @return The SObjectType
   */
  SObjectType getSObjectType();
}
