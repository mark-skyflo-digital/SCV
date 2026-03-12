@IsTest
public with sharing class ScvCommonRestTest {
  private static final String EX_MSG = 'This is a test exception';

  @IsTest
  public static void itShouldValidateRequestEmptyBody() {
    //GIVEN
    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/v1/accounts';
    req.httpMethod = 'POST';
    req.requestBody = Blob.valueOf('');
    RestContext.request = req;

    //WHEN
    Exception expectedException;
    Test.startTest();
    try {
      ScvCommonRest.validateRequest();
    } catch (Exception e) {
      expectedException = e;
    }
    Test.stopTest();

    //THEN
    Assert.isNotNull(expectedException, 'Exception should be thrown');
    Assert.areEqual(
      ScvCommonRest.EMPTY_REQUEST_BODY_ERR_MSG,
      expectedException.getMessage(),
      'Exception message should be correct'
    );
    Assert.areEqual(
      ScvCommonRest.ScvRestException.class.getName(),
      expectedException.getTypeName(),
      'Exception type should be ScvRestCommon.ScvRestException'
    );
  }

  @IsTest
  public static void itShouldValidateRequestSmallBody() {
    //GIVEN
    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/v1/accounts';
    req.httpMethod = 'POST';
    req.requestBody = Blob.valueOf('{"totalSize": 2,"done": true,}');
    RestContext.request = req;

    //WHEN
    Exception expectedException;
    Test.startTest();
    try {
      ScvCommonRest.validateRequest();
    } catch (Exception e) {
      expectedException = e;
      ScvCommonRest.debugException(e);
      ScvCommonRest.ErrorResponse errorResponse = new ScvCommonRest.ErrorResponse(
        e.getMessage(),
        e.getTypeName()
      );

      System.debug('%%%  errorResponse:' + errorResponse);
    }

    Test.stopTest();

    //THEN
    Assert.isNotNull(expectedException, 'Exception should be thrown');
    Assert.areEqual(
      ScvCommonRest.INVALID_REQUEST_BODY_ERR_MSG,
      expectedException.getMessage(),
      'Exception message should be correct'
    );
    Assert.areEqual(
      ScvCommonRest.ScvRestException.class.getName(),
      expectedException.getTypeName(),
      'Exception type should be ScvRestCommon.ScvRestException'
    );
  }

  @IsTest
  public static void itShouldHandleExceptionsCustom() {
    //GIVEN- an exception
    Exception expectedException;
    RestContext.response = new RestResponse();

    Test.startTest();
    try {
      throw new ScvCommonRest.ScvRestException(EX_MSG);
    } catch (Exception e) {
      expectedException = e;
    }
    Test.stopTest();

    //WHEN
    ScvCommonRest.ErrorResponse errorResponse = ScvCommonRest.handleExceptions(
      expectedException
    );

    //THEN
    Assert.areEqual(
      EX_MSG,
      errorResponse.message,
      'Exception message should be correct'
    );
    Assert.areEqual(
      ScvCommonRest.ScvRestException.class.getName(),
      errorResponse.errorCode,
      'Exception type should be ScvRestCommon.ScvRestException'
    );
    Assert.areEqual(
      400,
      RestContext.response.statusCode,
      'Status code should be 400'
    );
  }

  @IsTest
  public static void itShouldHandleExceptionsDml() {
    //GIVEN- an exception
    Exception expectedException;
    RestContext.response = new RestResponse();

    Test.startTest();
    try {
      insert new Account();
    } catch (Exception e) {
      expectedException = e;
    }
    Test.stopTest();

    //WHEN
    ScvCommonRest.ErrorResponse errorResponse = ScvCommonRest.handleExceptions(
      expectedException
    );

    //THEN
    Assert.areEqual(
      '1 DML errors occurred.',
      errorResponse.message,
      'Exception message should be correct'
    );
    Assert.areEqual(
      'System.DmlException',
      errorResponse.errorCode,
      'Exception type should be System.DmlException'
    );
    Assert.areEqual(
      500,
      RestContext.response.statusCode,
      'Status code should be 500'
    );
  }

  @IsTest
  public static void itShouldHandleExceptionsGeneral() {
    //GIVEN- an exception
    Exception expectedException;
    RestContext.response = new RestResponse();

    Test.startTest();
    try {
      List<Account> accs;
      Account acc = accs[0];
    } catch (Exception e) {
      expectedException = e;
    }
    Test.stopTest();

    //WHEN
    ScvCommonRest.ErrorResponse errorResponse = ScvCommonRest.handleExceptions(
      expectedException
    );

    //THEN
    Assert.areEqual(
      'Attempttode-referenceanullobject'.deleteWhitespace(),
      errorResponse.message.left(37).deleteWhitespace(),
      'Exception message should be correct'
    );
    Assert.areEqual(
      'System.NullPointerException',
      errorResponse.errorCode,
      'Exception type should be System.NullPointerException'
    );
    Assert.areEqual(
      500,
      RestContext.response.statusCode,
      'Status code should be 500'
    );
  }
  @IsTest
  public static void itShouldHandleExceptionsNoException() {
    //GIVEN- an exception
    Exception expectedException;
    RestContext.response = new RestResponse();

    //WHEN
    ScvCommonRest.ErrorResponse errorResponse = ScvCommonRest.handleExceptions(
      expectedException
    );

    //THEN
    Assert.isNull(errorResponse, 'Exception should be null');
  }
}
