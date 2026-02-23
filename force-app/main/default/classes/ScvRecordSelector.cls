public interface ScvRecordSelector {
  List<SObject> getCreatedRecords(Set<Id> createdRecordIds);
  SObjectType getSObjectType();
}
