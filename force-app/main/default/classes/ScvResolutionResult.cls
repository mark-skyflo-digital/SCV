//CANONICAL RESOLUTION RESULT
global class ScvResolutionResult {
  public String Id { get; private set; }
  public String resolvedRecordUid { get; private set; }
  public String masterCrmId { get; private set; }
  public List<ScvRecordError> recordErrors { get; private set; }

  public ScvResolutionResult(
    String Id,
    String resolvedRecordUid,
    String masterCrmId,
    List<ScvRecordError> recordErrors
  ) {
    this.Id = Id;
    this.resolvedRecordUid = resolvedRecordUid;
    this.masterCrmId = masterCrmId;
    this.recordErrors = recordErrors;
  }
}
//
