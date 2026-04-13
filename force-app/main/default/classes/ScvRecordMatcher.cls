public interface ScvRecordMatcher {
  List<ScvResolutionResult> getResolutionResults();
  List<SObject> getRecordsToCreate();
  Map<String, String> getRecordIdentifierToSourceId();
  SObjectType getSObjectType();
  List<SObject> getDuplicateRecords();
  Void setExistingRecords(List<SObject> existingRecords);
  Void processRecords(List<SObject> validRecords);
  Map<String, ScvResolutionResult> getChildIdToResolutionResults();
  ScvSourceSystem getSourceSystem();
}
