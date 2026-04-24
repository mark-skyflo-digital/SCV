/**
 * Canonical UID resolution result
 * @author Paul Bircham (SCV)
 * @since v1.0
 */
@SuppressWarnings('PMD.AvoidGlobalModifier') // part of API contract
global class ScvResolutionResult {
  /**
   * The source system record id
   */
  @SuppressWarnings(
    'PMD.PropertyNamingConventions'
  ) // required for API contract
  public String Id { get; private set; }
  /**
   * The resolved UID for this source system record (blank if errors)
   */
  public String resolvedRecordUid { get; private set; }
  /**
   * The resolved master crm record id for this source system record (blank if errors)
   */
  public String masterCrmId { get; private set; }
  /**
   * UID resolution errors (blank if no errors)
   */
  public List<ScvRecordError> recordErrors { get; private set; }

  /**
   * Creates a resolution result
   * @param Id The source system record id
   * @param resolvedRecordUid The resolved UID for this source system record (blank if errors)
   * @param masterCrmId The resolved master crm record id for this source system record (blank if errors)
   * @param recordErrors UID resolution errors (blank if no errors)
   */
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
