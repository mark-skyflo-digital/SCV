//CANONICAL RESOLUTION RESULT
@SuppressWarnings('PMD.AvoidGlobalModifier') // part of API contract
global class ScvResolutionResult {
  @SuppressWarnings(
    'PMD.PropertyNamingConventions'
  ) // required for API contract
  public String Id { get; private set; }
  public String resolvedRecordUid { get; private set; }
  public String masterCrmId { get; private set; }
  public List<ScvRecordError> recordErrors { get; private set; }

  @SuppressWarnings('PMD.ExcessiveParameterList') // required for API contract
  public ScvResolutionResult(
    @SuppressWarnings(
      'PMD.FormalParameterNamingConventions'
    ) // required for API contract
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
