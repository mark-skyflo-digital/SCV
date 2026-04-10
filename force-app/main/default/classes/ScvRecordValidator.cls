public interface ScvRecordValidator {
  List<ScvResolutionResult> getResolutionResults();
  List<SObject> getValidRecords(List<SObject> recordsToValidate);
  SObjectType getSObjectType();
  String getRecordIdentifierField();
  Map<String, ScvResolutionResult> getChildIdToResolutionResults();
}
