@IsTest
public with sharing class ScvUidResolutionServiceTest {
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID3 = '001Pt00000ZDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID4 = '001Pt00000CDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID5 = '001Pt00000DDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID6 = '001Pt00000EDuYyIAL';
  private static final String ACC_NAME1 = 'Account1';
  private static final String ACC_NAME2 = 'Account2';
  private static final String ACC_NAME3 = 'Account3';
  private static final String ACC_NAME4 = 'Account4';
  private static final String ACC_6_NAME = 'Account6';
  private static final string ACC_NUM1 = '1234567890';
  private static final String CON_NAME1 = 'Contact1';
  private static final String CON_EMAIL1 = 'test@test.com';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID1 = '003Pt00000VyA0HIAV';
  private static final string MOCK_SAVE_RESULT = '[{"id":"001Pt00000YAS2fIAH","success":true,"errors":[]},{"id":"001Pt00000YAS2gIAH","success":true,"errors":[]},{"success":false,"errors":[{"statusCode":"STRING_TOO_LONG","message":"Organisation Name: data value too large: TestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTest (max length=255)","fields":["Name"]}]}]';

  @IsTest
  public static void itShouldRetrieveSuppliedSaveResultAccounts() {
    //GIVEN - a list of mock accounts
    List<Database.SaveResult> expectedSr = new List<Database.SaveResult>{
      (Database.SaveResult) JSON.deserialize(
        '{"success":true,"id":"' + ACC_ID1 + '"}',
        Database.SaveResult.class
      )
    };

    //WHEN - getSaveResults is called
    ScvUidResolutionService surs = getSurs();
    surs.saveResult = expectedSr;

    //THEN - the mocked records are returned
    List<Database.SaveResult> receivedSr = surs.insertRecords(
      new List<Account>()
    );
    Assert.areEqual(1, receivedSr.size(), 'Only 1 account should be returned');
    Assert.areEqual(
      ACC_ID1,
      receivedSr[0].getId(),
      'Account 1 should be returned'
    );
  }

  @IsTest
  public static void itShouldParseStandardDatabaseErrorsAccounts() {
    //GIVEN
    List<Account> accs = new List<Account>{
      new Account(Name = ACC_NAME1),
      new Account(), //Missing required field 'Name'
      new Account(Name = ACC_NAME2)
    };
    List<Database.SaveResult> saveRes = Database.insert(accs, false);

    //Also validates the save results are in the same order as the corresponding list of inserted accounts
    Assert.areEqual(
      0,
      saveRes[0].getErrors().size(),
      'Account 1 should be valid'
    );
    Assert.areNotEqual(
      0,
      saveRes[1].getErrors().size(),
      'Account 2 should be invalid'
    );
    Assert.areEqual(
      0,
      saveRes[2].getErrors().size(),
      'Account 3 should be valid'
    );

    List<Database.Error> saveErrors = saveRes[1].getErrors();

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvRecordError> recordErrors = ScvRecordError.parseErrors(saveErrors);

    //THEN
    Assert.areEqual(1, recordErrors.size(), 'Only 1 error should be returned');
    Assert.areEqual(
      'Required fields are missing: [Name]',
      recordErrors[0].errorMessage,
      'Error message should be Required fields are missing: [Name]'
    );
    Assert.areEqual(
      'REQUIRED_FIELD_MISSING',
      recordErrors[0].errorStatusCode,
      'Error status code should be REQUIRED_FIELD_MISSING'
    );
    Assert.areEqual(
      1,
      recordErrors[0].errorFields.size(),
      'Error fields should be Name'
    );
    Assert.areEqual(
      1,
      recordErrors[0].errorFields.size(),
      'Error fields should be Name'
    );
    Assert.areEqual(
      'Name',
      recordErrors[0].errorFields[0],
      'Error fields should be Name'
    );
  }

  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  @IsTest
  public static void itShouldProcessSaveResultsAccounts() {
    //GIVEN
    List<Database.SaveResult> saveResult = (List<Database.SaveResult>) JSON.deserialize(
      MOCK_SAVE_RESULT,
      List<Database.SaveResult>.class
    );
    Assert.areEqual(3, saveResult.size(), '3 save results should be returned');

    List<Account> recordsToCreate = new List<Account>{
      new Account(Name = ACC_NAME1),
      new Account(Name = ACC_NAME2),
      new Account(Name = ACC_NAME3)
    };
    Map<String, Id> recordIdentifierToSourceId = new Map<String, Id>{
      ACC_NAME1 => '001Pt00000YAS2fIAH',
      ACC_NAME2 => '001Pt00000YAS2gIAH',
      ACC_NAME3 => ACC_ID3
    };
    String recordIdentifierField = 'Name';

    //WHEN
    ScvUidResolutionService surs = getSurs();
    Set<Id> createdRecords = surs.processSaveResults(
      saveResult,
      recordsToCreate,
      recordIdentifierField
    );

    //THEN
    //ACC_ID1 & ACC_ID2 should have been created
    Assert.areEqual(
      2,
      createdRecords.size(),
      'Only 2 accounts should be created'
    );
    Assert.isTrue(
      createdRecords.contains(recordIdentifierToSourceId.get(ACC_NAME1)),
      'Account 1 should have been created'
    );
    Assert.isTrue(
      createdRecords.contains(recordIdentifierToSourceId.get(ACC_NAME2)),
      'Account 2 should have been created'
    );

    //ACC_ID3 should have produced an error
    Assert.areEqual(
      1,
      surs.resolutionResult.size(),
      'Only 1 error should be returned'
    );
    Assert.isNull(
      surs.resolutionResult[0].Id,
      'Account 3 should not have been created'
    );
    Assert.areEqual(
      1,
      surs.resolutionResult[0].recordErrors.size(),
      'Only 1 error should be returned'
    );
    Assert.areEqual(
      'STRING_TOO_LONG',
      surs.resolutionResult[0].recordErrors[0].errorStatusCode,
      'Error status code should be STRING_TOO_LONG'
    );
    Assert.areEqual(
      1,
      surs.resolutionResult[0].recordErrors[0].errorFields.size(),
      'Error fields should be Name'
    );
    Assert.areEqual(
      'Name',
      surs.resolutionResult[0].recordErrors[0].errorFields[0],
      'Error fields should be Name'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //false-positive
  @IsTest
  public static void itShouldGetResolvedUidsAccounts_integration() {
    //GIVEN
    //Create some accounts in the database
    Account acc1 = new Account(Name = ACC_NAME1);
    Account acc2 = new Account(Name = ACC_NAME2);
    Account acc3 = new Account(Name = ACC_NAME3, AccountNumber = ACC_NUM1);
    List<Account> accs = new List<Account>{ acc1, acc2, acc3 };
    insert accs;
    accs = [SELECT Id, Name, AccountNumber, SCV_UID__c FROM Account];
    Assert.areEqual(3, accs.size(), '3 accounts should be created');

    Map<String, String> nameToUids = new Map<String, String>();
    Map<String, String> accountNumberToUids = new Map<String, String>();
    for (Account a : accs) {
      nameToUids.put(a.Name, a.SCV_UID__c);
      if (a.AccountNumber != null) {
        accountNumberToUids.put(a.AccountNumber, a.SCV_UID__c);
      }
    }

    //Exercise the service with accounts
    Account acc1b = new Account(Name = ACC_NAME1, Id = ACC_ID1);
    Account acc2b = new Account(Name = ACC_NAME2, Id = ACC_ID2);
    //Add an account this will not match (which will result in a new account being created)
    Account acc4 = new Account(Name = ACC_NAME4, Id = ACC_ID4);
    //Add an account without a name (which results in an exception for that record)
    Account acc5 = new Account(Id = ACC_ID5);
    //Add an account to match on company number
    Account acc6 = new Account(
      Id = ACC_ID6,
      Name = 'A Company',
      AccountNumber = ACC_NUM1
    );

    List<Account> sourceAccs = new List<Account>{
      acc1b,
      acc2b,
      acc4,
      acc5,
      acc6
    };

    Map<String, Id> nameToSourceId = new Map<String, Id>{
      ACC_NAME1 => ACC_ID1,
      ACC_NAME2 => ACC_ID2,
      ACC_NAME4 => ACC_ID4,
      'A Company' => ACC_ID6
    };
    Map<Id, String> sourceIdToName = new Map<Id, String>{
      ACC_ID1 => ACC_NAME1,
      ACC_ID2 => ACC_NAME2
    };

    Map<Id, String> sourceIdToAccountNumber = new Map<Id, String>{
      ACC_ID6 => ACC_NUM1
    };

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results = surs.getResolvedUids(sourceAccs);

    //THEN
    for (ScvResolutionResult res : results) {
      System.debug('result Id ' + res.Id);
    }

    Assert.areEqual(
      sourceAccs.size(),
      results.size(),
      'Each source account passed should produce a result'
    );
    Set<Id> resultSourceIds = new Set<Id>();
    for (ScvResolutionResult res : results) {
      resultSourceIds.add(res.Id);
      if (res.Id == ACC_ID4) {
        Assert.isNotNull(
          res.resolvedRecordUid,
          'This UID should have been generated by a new account being inserted'
        );
        Assert.areEqual(
          0,
          res.recordErrors.size(),
          'This record should have no exceptions'
        );
      } else if (res.Id == ACC_ID5) {
        Assert.areEqual(
          '',
          res.resolvedRecordUid,
          'This record should have no resolved UID'
        );
        Assert.areEqual(
          ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(
            ScvRecordError.Type.NO_ACC_NAME
          ),
          res.recordErrors[0].errorMessage,
          'This record should have the expected exception recorded'
        );
      } else if (res.Id == ACC_ID1 || res.Id == ACC_ID2) {
        String resName = sourceIdToName.get(res.Id);
        String expectedUid = nameToUids.get(resName);
        Assert.areEqual(
          expectedUid,
          res.resolvedRecordUid,
          'This UID should have matched to an account in the test db, res.Id: ' +
            res.Id +
            ', resName: ' +
            resName
        );
        Assert.areEqual(
          0,
          res.recordErrors.size(),
          'This record should have no exceptions'
        );
      } else if (res.Id == ACC_ID6) {
        String resAccountNumber = sourceIdToAccountNumber.get(res.Id);
        String expectedUid = accountNumberToUids.get(resAccountNumber);
        Assert.areEqual(
          expectedUid,
          res.resolvedRecordUid,
          'This UID should have matched to an account in the test db, res.Id: ' +
            res.Id +
            ', resAccountNumber: ' +
            resAccountNumber
        );
        Assert.areEqual(
          0,
          res.recordErrors.size(),
          'This record should have no exceptions'
        );
      }
    }
    Assert.isTrue(
      resultSourceIds.contains(ACC_ID1) &&
        resultSourceIds.contains(ACC_ID2) &&
        resultSourceIds.contains(ACC_ID4) &&
        resultSourceIds.contains(ACC_ID5),
      'Results should contain the expected source ids'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //false-positive
  @IsTest
  public static void itShouldGetResolvedUidsAccounts_integration2() {
    //GIVEN - an account with both name and account number that do not match to a db record
    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1
    );

    //Exercise the service with accounts

    List<Account> sourceAccs = new List<Account>{ acc1 };

    Map<String, Id> nameToSourceId = new Map<String, Id>{
      ACC_NAME1 => ACC_ID1
    };
    Map<Id, String> sourceIdToName = new Map<Id, String>{
      ACC_ID1 => ACC_NAME1
    };

    Map<Id, String> sourceIdToAccountNumber = new Map<Id, String>{
      ACC_ID1 => ACC_NUM1
    };

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results = surs.getResolvedUids(sourceAccs);

    //THEN - the resolution result should be fully populated
    Assert.areEqual(1, results.size(), '1 result is expected');
    ScvResolutionResult result = results[0];
    Assert.areEqual(ACC_ID1, result.Id, 'The correct Id should be returned');
    Assert.isNotNull(result.masterCrmId, 'The masterCrmId should be populated');
    Assert.isNotNull(
      result.resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'This record should have no errors'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //false-positive
  @IsTest
  public static void itShouldGetResolvedUidsAccounts_integration3() {
    //GIVEN - an account with name that does match to a db record
    //Db record
    Account acc1 = new Account(
      Name = ACC_NAME1 //match key
    );
    insert acc1;
    acc1 = [SELECT Id, SCV_UID__c FROM Account WHERE Id = :acc1.Id];

    //Exercise the service with accounts
    Account acc1b = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME1 //match key
    );

    List<Account> sourceAccs = new List<Account>{ acc1b };

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results = surs.getResolvedUids(sourceAccs);

    //THEN - the resolution result should be fully populated
    Assert.areEqual(1, results.size(), '1 matched record is expected');
    ScvResolutionResult result = results[0];
    Assert.areEqual(
      ACC_ID2,
      result.Id,
      'The correct source system Id should be returned'
    );
    Assert.areEqual(
      acc1.Id,
      result.masterCrmId,
      'The masterCrmId should be populated correctly'
    );
    Assert.areEqual(
      acc1.SCV_UID__c,
      result.resolvedRecordUid,
      'The resolvedRecordUid should be populated correctly'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'This record should have no errors'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //false-positive
  @IsTest
  public static void itShouldGetResolvedUidsAccounts_integration4() {
    //GIVEN - an account with account number that does match to a db record
    //Db record
    Account acc1 = new Account(
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1 //match key
    );
    insert acc1;
    acc1 = [
      SELECT Id, AccountNumber, SCV_UID__c
      FROM Account
      WHERE Id = :acc1.Id
    ];

    //Exercise the service with accounts
    Account acc1b = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1 //match key
    );

    List<Account> sourceAccs = new List<Account>{ acc1b };

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results = surs.getResolvedUids(sourceAccs);

    //THEN - the resolution result should be fully populated
    Assert.areEqual(1, results.size(), '1 matched record is expected');
    ScvResolutionResult result = results[0];
    Assert.areEqual(
      ACC_ID2,
      result.Id,
      'The correct source system Id should be returned'
    );
    Assert.areEqual(
      acc1.Id,
      result.masterCrmId,
      'The masterCrmId should be populated correctly'
    );
    Assert.areEqual(
      acc1.SCV_UID__c,
      result.resolvedRecordUid,
      'The resolvedRecordUid should be populated correctly'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'This record should have no errors'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //false-positive
  @IsTest
  public static void itShouldGetResolvedUidsAccounts_integration5() {
    //GIVEN - an account with account number that does match to a db record, name mis-match
    //Db record
    Account acc1 = new Account(
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1 //match key
    );
    insert acc1;
    acc1 = [
      SELECT Id, AccountNumber, SCV_UID__c
      FROM Account
      WHERE Id = :acc1.Id
    ];

    //Exercise the service with accounts
    Account acc1b = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME2, // mismatch on name
      AccountNumber = ACC_NUM1 //match key
    );

    List<Account> sourceAccs = new List<Account>{ acc1b };

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results = surs.getResolvedUids(sourceAccs);

    //THEN - the resolution result should be fully populated
    Assert.areEqual(1, results.size(), '1 matched record is expected');
    ScvResolutionResult result = results[0];
    Assert.areEqual(
      ACC_ID2,
      result.Id,
      'The correct source system Id should be returned'
    );
    Assert.areEqual(
      acc1.Id,
      result.masterCrmId,
      'The masterCrmId should be populated correctly'
    );
    Assert.areEqual(
      acc1.SCV_UID__c,
      result.resolvedRecordUid,
      'The resolvedRecordUid should be populated correctly'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'This record should have no errors'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') //false-positive
  @IsTest
  public static void itShouldGetResolvedUidsAccounts_integration_contactEmailCaseSensitivity() {
    //GIVEN - a contact with a lower case email address
    //Db records
    Account acc1 = new Account(Name = ACC_NAME1);
    insert acc1;
    acc1 = [
      SELECT Id, AccountNumber, SCV_UID__c
      FROM Account
      WHERE Id = :acc1.Id
    ];
    Contact con1 = new Contact(
      LastName = CON_NAME1,
      Email = CON_EMAIL1,
      AccountId = acc1.Id
    );
    insert con1;
    con1 = [
      SELECT Id, SCV_UID__c
      FROM Contact
      WHERE Id = :con1.Id
    ];

    //Exercise the service with source record
    Contact con2 = new Contact();
    con2.Id = CONTACT_ID1;
    con2.LastName = CON_NAME1;
    con2.Email = CON_EMAIL1.toUpperCase(); // email to upper case
    con2.Email__c = CON_EMAIL1.toUpperCase(); // email to upper case
    con2.AccountId = acc1.Id;

    List<Contact> sourceRecs = new List<Contact>{ con2 };

    //WHEN
    ScvUidResolutionService surs = getSurs(
      new Map<String, String>{ CONTACT_ID1 => acc1.SCV_UID__c }
    );
    List<ScvResolutionResult> results = surs.getResolvedUids(sourceRecs);

    //THEN - the source record should match despite Email case inconsitency
    Assert.areEqual(1, results.size(), '1 matched record is expected');
    ScvResolutionResult result = results[0];
    Assert.areEqual(
      CONTACT_ID1,
      result.Id,
      'The correct source system Id should be returned'
    );
    Assert.areEqual(
      con1.Id,
      result.masterCrmId,
      'The masterCrmId should be populated correctly'
    );
    Assert.areEqual(
      con1.SCV_UID__c,
      result.resolvedRecordUid,
      'The resolvedRecordUid should be populated correctly'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'This record should have no errors'
    );
  }

  //UTIL
  private static ScvUidResolutionService getSurs() {
    ScvUidResolutionService surs;

    surs = new ScvUidResolutionService(
      getScvRecordValidatorAccount(),
      new ScvAccountMatcher(),
      new ScvAccountSelector()
    );
    return surs;
  }
  private static ScvUidResolutionService getSurs(
    Map<String, String> sourceRecordIdToParentUid
  ) {
    ScvUidResolutionService surs = new ScvUidResolutionService(
      getScvRecordValidatorContact(),
      new ScvContactMatcher(sourceRecordIdToParentUid),
      new ScvContactSelector()
    );
    return surs;
  }

  private static ScvRecordValidator getScvRecordValidatorAccount() {
    return new ScvGenericValidator(
      Account.SObjectType,
      Account.Name,
      new Set<SObjectField>{ Account.Name },
      new Map<SObjectField, ScvRecordError.Type>{
        Account.Name => ScvRecordError.Type.NO_ACC_NAME
      }
    );
  }

  private static ScvRecordValidator getScvRecordValidatorContact() {
    return new ScvGenericValidator(
      Contact.SObjectType,
      Contact.Email__c,
      new Set<SObjectField>{ Contact.LastName, Contact.Email__c },
      new Map<SObjectField, ScvRecordError.Type>{
        Contact.Email__c => ScvRecordError.Type.NO_CON_EMAIL,
        Contact.LastName => ScvRecordError.Type.NO_CON_NAME
      }
    );
  }
}
