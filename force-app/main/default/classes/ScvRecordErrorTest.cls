@IsTest
public with sharing class ScvRecordErrorTest {
  @IsTest
  public static void itShouldParseErrorsUsingCustomErrorCode() {
    //GIVEN

    //WHEN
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
  }
}
