/**
 * Provides a contract for record validators
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public interface ScvRecordValidator {
  /**
   * Gets the resolution results
   * @return The resolution results
   */
  List<ScvResolutionResult> getResolutionResults();
  /**
   * Accepts un-validated records and validates them, stripping invalid records,
   * creating resolution results for failed records
   * @param recordsToValidate Unvalidated records to validate
   * @return Valid records
   */
  List<SObject> getValidRecords(List<SObject> recordsToValidate);
  /**
   * The SObjectType that this selector processes
   * @return The SObjectType
   */
  SObjectType getSObjectType();
  /**
   * Gets the specified record identifier field as a string
   * @return The specific field used to identify records
   */
  String getRecordIdentifierField();
  /**
   * Provides the resolution results (matches or terminal result request records)
   * @return Resolution results organisaed by child record Id => resolution result
   */
  Map<String, ScvResolutionResult> getChildIdToResolutionResults();
}
