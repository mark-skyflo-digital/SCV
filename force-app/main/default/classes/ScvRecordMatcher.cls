/**
 * Provides a contract for record matchers
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
public interface ScvRecordMatcher {
  /**
   * The non-match, non-error, records to create
   * @return Records prepared for creation
   */
  List<SObject> getRecordsToCreate();
  /**
   * Linkage map
   * @return Map that allows a 'record identifer' to be used to lookup the
   * source system record Id, E.g., using an Email to determine the source system record id
   * 'test@test.com' => '003Pt00000adfiRIAQ'
   */
  Map<String, String> getRecordIdentifierToSourceId();
  /**
   * The SObjectType that this matcher processes
   * @return The SObjectType
   */
  SObjectType getSObjectType();
  /**
   * The request records identified as duplicates
   * @return The duplicate records
   */
  List<SObject> getDuplicateRecords();
  /**
   * Setter for exisitng records to provide a match corpus of records
   * in duplicate management and test scenarios
   * @param existingRecords The records to set as existing records
   */
  Void setExistingRecords(List<SObject> existingRecords);
  /**
   * Processes valid request Contacts to produce resolution results
   * where a final result is known (match or error), or reocords to create
   * where no final result is determined
   * @param validRecords Request validated canonical Contact records
   */
  Void processRecords(List<SObject> validRecords);
  /**
   * Provides the resolution results (matches or terminal result request records)
   * @return Resolution results organisaed by child record Id => resolution result
   */
  Map<String, ScvResolutionResult> getChildIdToResolutionResults();
  /**
   * Returns the source system this matcher has been created to use with
   * @return The source system
   */
  ScvSourceSystem getSourceSystem();
}
