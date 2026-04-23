@IsTest
public with sharing class ScvRecordErrorTest {
  @IsTest
  public static void itShouldParseErrorsUsingCustomErrorCode() {
    //GIVEN

    //WHEN
    ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.REC_GEN_ERROR);
    List<ScvRecordError> recordErrors = ScvRecordError.parseErrors(
      ScvRecordError.Type.NO_ACC_NAME
    );

    //THEN
    Assert.areEqual(1, recordErrors.size(), '1 error is expected');
    ScvRecordError recordError = recordErrors[0];
    Assert.areEqual(
      String.valueOf(ScvRecordError.Type.NO_ACC_NAME),
      recordError.errorStatusCode,
      'Correct status code was expected'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_ACC_NAME),
      recordError.errorMessage,
      'Correct message was expected'
    );
    Assert.areEqual(
      0,
      recordError.errorFields.size(),
      'No error fields were expected'
    );
    Assert.areEqual(
      'ErrorCode=NO_ACC_NAME, ErrorMessage=Mandatory field missing, ErrorFields=()',
      recordError.toString(),
      'The string representation of the error should match the expected value'
    );
  }
}
