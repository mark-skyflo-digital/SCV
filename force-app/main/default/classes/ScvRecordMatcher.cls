public interface ScvRecordMatcher {
  List<ScvResolutionResult> getResolutionResults();
  List<SObject> getRecordsToCreate(List<SObject> validRecords);
  Map<String, Id> getRecordIdentifierToSourceId();
  SObjectType getSObjectType();
}
