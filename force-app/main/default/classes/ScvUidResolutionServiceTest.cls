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
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID7 = '001Pt00000FDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID8 = '001Pt00000GDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID9 = '001Pt00000HDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID10 = '001Pt00000IDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID11 = '001Pt00000JDuYyIAL';
  private static final String ACC_NAME1 = 'Account1';
  private static final String ACC_NAME2 = 'Account2';
  private static final String ACC_NAME3 = 'Account3';
  private static final String ACC_NAME4 = 'Account4';
  private static final String ACC_NAME5 = 'Account5';
  private static final String ACC_NAME6 = 'Account6';
  private static final String ACC_NAME7 = 'Account7';
  private static final String ACC_NAME8 = 'Account8';
  private static final String ACC_NAME9 = 'Account9';
  private static final string ACC_NUM1 = '1234567890';
  private static final string ACC_NUM2 = '998877665544';
  private static final string ACC_NUM3 = '111222';
  private static final string ACC_NUM4 = '333444';
  private static final string ACC_NUM5 = '555666';
  private static final string ACC_NUM6 = '777888';
  private static final string ACC_NUM7 = '999000';
  private static final String CON_NAME1 = 'Contact1';
  private static final String CON_EMAIL1 = 'test@test.com';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID1 = '003Pt00000VyA0HIAV';
  private static final string MOCK_SAVE_RESULT = '[{"id":"001Pt00000YAS2fIAH","success":true,"errors":[]},{"id":"001Pt00000YAS2gIAH","success":true,"errors":[]},{"success":false,"errors":[{"statusCode":"STRING_TOO_LONG","message":"Organisation Name: data value too large: TestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTestTest (max length=255)","fields":["Name"]}]}]';
  private static final ScvSourceSystem SOURCE_SYSTEM = ScvSourceSystem.BG;
  private static final string PER_ACC_FIRST_NAME = 'Test';
  private static final string PER_ACC_LAST_NAME = 'Person Account';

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
    List<ScvResolutionResult> results = surs.getChildIdToResolutionResult()
      .values();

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
    Assert.areEqual(1, results.size(), 'Only 1 error should be returned');
    Assert.isNull(results[0].Id, 'Account 3 should not have been created');

    Assert.areEqual(
      1,
      results[0].recordErrors.size(),
      'Only 1 error should be returned'
    );
    Assert.areEqual(
      'STRING_TOO_LONG',
      results[0].recordErrors[0].errorStatusCode,
      'Error status code should be STRING_TOO_LONG'
    );
    Assert.areEqual(
      1,
      results[0].recordErrors[0].errorFields.size(),
      'Error fields should be Name'
    );
    Assert.areEqual(
      'Name',
      results[0].recordErrors[0].errorFields[0],
      'Error fields should be Name'
    );
  }

  @IsTest
  public static void itShouldGetResolvedUidsAccountsIntegration() {
    //GIVEN
    //Create some accounts in the database
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(Name = ACC_NAME1);
    Account acc2 = new Account(Name = ACC_NAME2);
    Account acc3 = new Account(Name = ACC_NAME3, AccountNumber = ACC_NUM1);
    List<Account> accs = new List<Account>{ acc1, acc2, acc3 };
    System.runAs(testUser) {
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
      Account acc1b = new Account(
        Name = ACC_NAME1,
        Id = ACC_ID1,
        AccountSource__c = ACC_ID1
      );
      Account acc2b = new Account(
        Name = ACC_NAME2,
        Id = ACC_ID2,
        AccountSource__c = ACC_ID2
      );
      //Add an account this will not match (which will result in a new account being created)
      Account acc4 = new Account(
        Name = ACC_NAME4,
        Id = ACC_ID4,
        AccountSource__c = ACC_ID4
      );
      //Add an account without a name (which results in an exception for that record)
      Account acc5 = new Account(Id = ACC_ID5, AccountSource__c = ACC_ID5);
      //Add an account to match on company number
      Account acc6 = new Account(
        Id = ACC_ID6,
        Name = 'A Company',
        AccountNumber = ACC_NUM1,
        AccountSource__c = ACC_ID6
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
            ScvRecordError.customErrorCodeToMsg.get(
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
  }

  @IsTest
  public static void itShouldGetResolvedUidsAccountsIntegrationNoPerms() {
    //GIVEN
    //Create some accounts in the database
    User testUser = ScvTestUtils.getTestUserWithNoPerms();
    Account acc1 = new Account(Name = ACC_NAME1);
    Account acc2 = new Account(Name = ACC_NAME2);
    Account acc3 = new Account(Name = ACC_NAME3, AccountNumber = ACC_NUM1);
    List<Account> accs = new List<Account>{ acc1, acc2, acc3 };
    Exception expectedException;
    try {
      System.runAs(testUser) {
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
        Account acc1b = new Account(
          Name = ACC_NAME1,
          Id = ACC_ID1,
          AccountSource__c = ACC_ID1
        );
        Account acc2b = new Account(
          Name = ACC_NAME2,
          Id = ACC_ID2,
          AccountSource__c = ACC_ID2
        );
        //Add an account this will not match (which will result in a new account being created)
        Account acc4 = new Account(
          Name = ACC_NAME4,
          Id = ACC_ID4,
          AccountSource__c = ACC_ID4
        );
        //Add an account without a name (which results in an exception for that record)
        Account acc5 = new Account(Id = ACC_ID5, AccountSource__c = ACC_ID5);
        //Add an account to match on company number
        Account acc6 = new Account(
          Id = ACC_ID6,
          Name = 'A Company',
          AccountNumber = ACC_NUM1,
          AccountSource__c = ACC_ID6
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
      }
    } catch (Exception e) {
      expectedException = e;
    }
    Assert.isNotNull(
      expectedException,
      'This operation should fail due to lack of permissions'
    );
  }

  @IsTest
  public static void itShouldGetResolvedUidsAccountsIntegration2() {
    //GIVEN - an account with both name and account number that do not match to a db record
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID1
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
    List<ScvResolutionResult> results;
    ScvUidResolutionService surs = getSurs();
    System.runAs(testUser) {
      results = surs.getResolvedUids(sourceAccs);
    }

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

  @IsTest
  public static void itShouldGetResolvedUidsAccountsIntegration3() {
    //GIVEN - an account with name that does match to a db record
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    //Db record
    Account acc1 = new Account(
      Name = ACC_NAME1 //match key
    );
    insert acc1;
    acc1 = [SELECT Id, SCV_UID__c FROM Account WHERE Id = :acc1.Id];

    //Exercise the service with accounts
    Account acc1b = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME1, //match key
      AccountSource__c = ACC_ID2
    );

    List<Account> sourceAccs = new List<Account>{ acc1b };

    //WHEN
    List<ScvResolutionResult> results;
    ScvUidResolutionService surs = getSurs();
    System.runAs(testUser) {
      results = surs.getResolvedUids(sourceAccs);
    }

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

  @IsTest
  public static void itShouldGetResolvedUidsAccountsIntegration4() {
    //GIVEN - an account with account number that does match to a db record
    //Db record
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1 //match key
    );
    insert acc1;
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      acc1 = [
        SELECT Id, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id = :acc1.Id
      ];

      //Exercise the service with accounts
      Account acc1b = new Account(
        Id = ACC_ID2,
        Name = ACC_NAME1,
        AccountNumber = ACC_NUM1, //match key
        AccountSource__c = ACC_ID2
      );

      List<Account> sourceAccs = new List<Account>{ acc1b };

      //WHEN
      ScvUidResolutionService surs = getSurs();
      results = surs.getResolvedUids(sourceAccs);
    }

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

  @IsTest
  public static void itShouldGetResolvedUidsAccountsIntegration5() {
    //GIVEN - an account with account number that does match to a db record, name mis-match
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    //Db record
    Account acc1 = new Account(
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1 //match key
    );
    insert acc1;
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      acc1 = [
        SELECT Id, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id = :acc1.Id
      ];

      //Exercise the service with accounts
      Account acc1b = new Account(
        Id = ACC_ID2,
        Name = ACC_NAME2, // mismatch on name
        AccountNumber = ACC_NUM1, //match key
        AccountSource__c = ACC_ID2
      );

      List<Account> sourceAccs = new List<Account>{ acc1b };

      //WHEN
      ScvUidResolutionService surs = getSurs();
      results = surs.getResolvedUids(sourceAccs);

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
  }

  @IsTest
  public static void itShouldGetResolvedUidsAccountsUntegrationContactEmailCaseSensitivity() {
    //GIVEN - a contact with a lower case email address
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    //Db records
    System.runAs(testUser) {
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
      con2.ContactSource__c = CONTACT_ID1;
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
  }

  @IsTest
  public static void itShouldHandleDuplicateRequestRecordsNameIntegration1() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountSource__c = ACC_ID1
    );
    Account acc2 = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME1,
      AccountSource__c = ACC_ID2
    ); //dupe on name

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> result;
    System.runAs(testUser) {
      result = surs.getResolvedUids(new List<Account>{ acc1, acc2 });
    }

    //THEN
    Assert.areEqual(2, result.size(), '2 results are expected');
    Assert.areNotEqual(
      '',
      result[0].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areNotEqual(
      '',
      result[1].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areEqual(
      0,
      result[0].recordErrors.size(),
      'The recordErrors should be empty'
    );
    Assert.areEqual(
      0,
      result[1].recordErrors.size(),
      'The recordErrors should be empty'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateRequestRecordsAccountNumberIntegration1() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID1
    );
    Account acc2 = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME2,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID2
    ); //dupe on acc num

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      results = surs.getResolvedUids(new List<Account>{ acc1, acc2 });
    }

    //THEN
    Assert.areEqual(2, results.size(), '2 results are expected');
    Assert.areNotEqual(
      '',
      results[0].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areNotEqual(
      '',
      results[1].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'The recordErrors should be empty'
    );
    Assert.areEqual(
      0,
      results[1].recordErrors.size(),
      'The recordErrors should be empty'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateRequestRecordsAccountNumberIntegration2() {
    //GIVEN - one unique and two dupes service accounts
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID1
    ); // this account should be created in the db
    Account acc2 = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME2,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID2
    ); //dupe on acc num, should not be created
    Account acc3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID3
    ); //dupe on acc num, should not be created

    //WHEN
    ScvUidResolutionService surs = getSurs();
    List<ScvResolutionResult> results;
    List<Account> dbAccounts;
    String uid;
    System.runAs(testUser) {
      results = surs.getResolvedUids(new List<Account>{ acc1, acc2, acc3 });

      //THEN - all three service accounts should have the same resolved uid
      dbAccounts = [SELECT Id, Name, SCV_UID__c FROM Account];
      Assert.areEqual(
        1,
        dbAccounts.size(),
        'There should be 1 account in the database'
      );
      Assert.areEqual(
        ACC_NAME1,
        dbAccounts[0].Name,
        'The account name should be ACC_NAME1'
      );
      uid = dbAccounts[0].SCV_UID__c;
    }
    Assert.areEqual(3, results.size(), '3 results are expected');
    Assert.areEqual(
      uid,
      results[0].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areEqual(
      uid,
      results[1].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areEqual(
      uid,
      results[2].resolvedRecordUid,
      'The resolvedRecordUid should be populated'
    );
    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'The recordErrors should be empty'
    );
    Assert.areEqual(
      0,
      results[1].recordErrors.size(),
      'The recordErrors should be empty'
    );
    Assert.areEqual(
      0,
      results[2].recordErrors.size(),
      'The recordErrors should be empty'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateRequestRecordsAccountNumberMixModeIntegration1() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM2,
      AccountSource__c = ACC_ID1
    ); // 1., this account should be created in the db
    Account acc2 = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME2,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID2
    ); //3., 7. match on acc num, should not be created
    Account acc3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID3
    ); //7. dupe on acc num, should not be created
    Account acc4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME9,
      AccountSource__c = ACC_ID4
    ); //2. match on Acc Name, should not be created
    Account acc5 = new Account(
      Id = ACC_ID5,
      Name = ACC_NAME9,
      AccountSource__c = ACC_ID5
    ); // 7 dupe on Acc Name, should not be created
    Account acc6 = new Account(
      Id = ACC_ID6,
      Name = ACC_NAME5,
      AccountSource__c = ACC_ID6
    ); //4. no match on Acc Name, should  be created
    Account acc7 = new Account(
      Id = ACC_ID7,
      Name = ACC_NAME5,
      AccountSource__c = ACC_ID7
    ); //4. dupe on Acc Name, should not be created
    Account acc8 = new Account(
      Id = ACC_ID8,
      Name = ACC_NAME6,
      AccountNumber = ACC_NUM4,
      AccountSource__c = ACC_ID8
    ); //5. no match on acc num, should  be created
    Account acc9 = new Account(
      Id = ACC_ID9,
      Name = ACC_NAME7,
      AccountNumber = ACC_NUM4,
      AccountSource__c = ACC_ID9
    ); //5. dupe on acc num, should not be created
    Account acc10 = new Account(
      Id = ACC_ID10,
      Name = ACC_NAME8,
      AccountNumber = ACC_NUM6,
      AccountSource__c = ACC_ID10
    ); //6. match on name, should not be created
    Account acc11 = new Account(
      Id = ACC_ID11,
      Name = ACC_NAME8,
      AccountNumber = ACC_NUM5,
      AccountSource__c = ACC_ID11
    ); //6. dupe on name, should not be created
    List<Account> serviceAccounts = new List<Account>{
      acc1,
      acc2,
      acc3,
      acc4,
      acc5,
      acc6,
      acc7,
      acc8,
      acc9,
      acc10,
      acc11
    };
    List<Id> serviceAccountIds = new List<Id>();
    for (Account a : serviceAccounts) {
      serviceAccountIds.add(a.Id);
    }

    //AND GIVEN - records in the db that matches acc2, acc8
    Account dbAcc1 = new Account(Name = ACC_NAME4, AccountNumber = ACC_NUM1); //3., 7.
    insert dbAcc1;
    Account dbAcc2 = new Account(Name = ACC_NAME8, AccountNumber = ACC_NUM3); //6.
    insert dbAcc2;
    Account dbAcc3 = new Account(Name = ACC_NAME9); //2.
    insert dbAcc3;
    Assert.areEqual(
      3,
      [SELECT Id FROM Account].size(),
      '3 accounts should be created in the db'
    );
    System.runAs(testUser) {
      dbAcc1 = [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id = :dbAcc1.Id
      ];
      dbAcc2 = [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id = :dbAcc2.Id
      ];
      dbAcc3 = [
        SELECT Id, Name, AccountNumber, SCV_UID__c
        FROM Account
        WHERE Id = :dbAcc3.Id
      ];

      Map<Id, String> serviceIdToResolvedUid = new Map<Id, String>{
        ACC_ID2 => dbAcc1.SCV_UID__c,
        ACC_ID3 => dbAcc1.SCV_UID__c,
        ACC_ID4 => dbAcc3.SCV_UID__c,
        ACC_ID5 => dbAcc3.SCV_UID__c,
        ACC_ID10 => dbAcc2.SCV_UID__c,
        ACC_ID11 => dbAcc2.SCV_UID__c
      };

      //WHEN
      ScvUidResolutionService surs = getSurs();
      List<ScvResolutionResult> result = surs.getResolvedUids(serviceAccounts);

      //THEN
      Assert.areEqual(11, result.size(), '11 results should be returned');
      Map<Id, String> resultServiceIdToResultUid = new Map<Id, String>();
      for (ScvResolutionResult res : result) {
        resultServiceIdToResultUid.put(res.Id, res.resolvedRecordUid);
        Assert.areEqual(
          0,
          res.recordErrors.size(),
          'The recordErrors should be empty'
        );
      }
      for (Id serviceAccId : serviceAccountIds) {
        Assert.isTrue(
          resultServiceIdToResultUid.keySet().contains(serviceAccId),
          'The service should resturn a result for each service account: ' +
          serviceAccId
        );
      }

      //acc1
      serviceIdToResolvedUid.put(
        ACC_ID1,
        [SELECT SCV_UID__c FROM Account WHERE AccountNumber = :ACC_NUM2]
        .SCV_UID__c
      );
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID1),
        resultServiceIdToResultUid.get(ACC_ID1),
        'The resolved uid should match the db account'
      );
      //acc2
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID2),
        resultServiceIdToResultUid.get(ACC_ID2),
        'The resolved uid should match the db account'
      );
      //acc3
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID3),
        resultServiceIdToResultUid.get(ACC_ID3),
        'The resolved uid should match the db account'
      );
      //acc4
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID4),
        resultServiceIdToResultUid.get(ACC_ID4),
        'The resolved uid should match the db account'
      );
      //acc5
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID5),
        resultServiceIdToResultUid.get(ACC_ID5),
        'The resolved uid should match the db account'
      );
      //acc6 & 7
      serviceIdToResolvedUid.put(
        ACC_ID6,
        [SELECT SCV_UID__c FROM Account WHERE Name = :ACC_NAME5].SCV_UID__c
      );
      serviceIdToResolvedUid.put(ACC_ID7, serviceIdToResolvedUid.get(ACC_ID6));
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID6),
        resultServiceIdToResultUid.get(ACC_ID6),
        'The resolved uid should match the db account'
      );
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID7),
        resultServiceIdToResultUid.get(ACC_ID7),
        'The resolved uid should match the db account'
      );
      //acc8 & 9
      serviceIdToResolvedUid.put(
        ACC_ID8,
        [SELECT SCV_UID__c FROM Account WHERE AccountNumber = :ACC_NUM4]
        .SCV_UID__c
      );
      serviceIdToResolvedUid.put(ACC_ID9, serviceIdToResolvedUid.get(ACC_ID8));
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID8),
        resultServiceIdToResultUid.get(ACC_ID8),
        'The resolved uid should match the db account'
      );
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID9),
        resultServiceIdToResultUid.get(ACC_ID9),
        'The resolved uid should match the db account'
      );
      //acc 10
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID10),
        resultServiceIdToResultUid.get(ACC_ID10),
        'The resolved uid should match the db account'
      );
      //acc 11
      Assert.areEqual(
        serviceIdToResolvedUid.get(ACC_ID11),
        resultServiceIdToResultUid.get(ACC_ID11),
        'The resolved uid should match the db account'
      );
    }
  }

  @IsTest
  public static void itShouldMatchToPersonAccountAccountElementIntegration() {
    //GIVEN - a person account in the db
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    System.runAs(testUser) {
      Account personAccount = new Account(
        FirstName = PER_ACC_FIRST_NAME,
        LastName = PER_ACC_LAST_NAME,
        RecordTypeId = getPersonAccountRtId()
      );
      insert personAccount;
      personAccount = [
        SELECT Id, SCV_UID__c
        FROM Account
        WHERE Id = :personAccount.Id
      ];

      // a service source record
      Account sourceAcc = new Account(
        Id = ACC_ID1,
        Name = PER_ACC_FIRST_NAME + ' ' + PER_ACC_LAST_NAME,
        AccountSource__c = ACC_ID1
      );
      /**
     *must always set AccountSource__c value, as the request parser temp stores 
     the source system record id here (cannot rely on Id field, as some source 
     systems do not send salesforce ids)
     */

      //WHEN
      ScvUidResolutionService surs = getSurs();
      List<ScvResolutionResult> results = surs.getResolvedUids(
        new List<Account>{ sourceAcc }
      );

      //THEN
      Assert.areEqual(
        1,
        results.size(),
        '1 result should be returned by the service'
      );
      ScvResolutionResult result = results[0];
      System.debug(result);
      Assert.areEqual(
        ACC_ID1,
        result.Id,
        'The id should be the same as the source system id'
      );
      Assert.areEqual(
        personAccount.Id,
        result.masterCrmId,
        'The id should be the same as the inserted record'
      );
      Assert.areEqual(
        personAccount.SCV_UID__c,
        result.resolvedRecordUid,
        'The UID should be the same as the inserted record'
      );
      Assert.areEqual(
        0,
        result.recordErrors.size(),
        'No record errors should be returned'
      );
    }
  }

  @IsTest
  public static void itShouldMatchToPersonAccountContactElementIntegration() {
    //GIVEN - a person account in the db
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    System.runAs(testUser) {
      Account personAccount = new Account(
        FirstName = PER_ACC_FIRST_NAME,
        LastName = PER_ACC_LAST_NAME,
        RecordTypeId = getPersonAccountRtId(),
        PersonEmail = CON_EMAIL1
      );
      insert personAccount;
      personAccount = [
        SELECT Id, SCV_UID__c, SCV_UID__pc, PersonContactId
        FROM Account
        WHERE Id = :personAccount.Id
      ];

      // a service source record
      Contact sourceCon = new Contact(
        Id = CONTACT_ID1,
        FirstName = PER_ACC_FIRST_NAME,
        LastName = PER_ACC_LAST_NAME,
        Email = CON_EMAIL1,
        ContactSource__c = CONTACT_ID1,
        AccountId = ACC_ID1
      );
      /**
     *must always set ContactSource__c value, as the request parser temp stores 
     the source system record id here (cannot rely on Id field, as some source 
     systems do not send salesforce ids)
     */
      Map<String, String> sourceRecordIdToParentUid = new Map<String, String>{
        CONTACT_ID1 => personAccount.SCV_UID__c
      };
      //WHEN
      ScvUidResolutionService surs = getSurs(sourceRecordIdToParentUid);
      List<ScvResolutionResult> results = surs.getResolvedUids(
        new List<Contact>{ sourceCon }
      );

      //THEN
      Assert.areEqual(
        1,
        results.size(),
        '1 result should be returned by the service'
      );
      ScvResolutionResult result = results[0];
      System.debug(result);
      Assert.areEqual(
        CONTACT_ID1,
        result.Id,
        'The id should be the same as the source system id'
      );
      Assert.areEqual(
        String.valueOf(personAccount.PersonContactId),
        result.masterCrmId,
        'The id should be the same as the inserted record\'s person account contact element\'s id'
      );
      Assert.areEqual(
        personAccount.SCV_UID__pc,
        result.resolvedRecordUid,
        'The UID should be the same as the inserted record\'s person account contact\'s uid'
      );
      Assert.areEqual(
        0,
        result.recordErrors.size(),
        'No record errors should be returned'
      );
    }
  }

  //UTIL
  private static ScvUidResolutionService getSurs() {
    ScvUidResolutionService surs;

    surs = new ScvUidResolutionService(
      getScvRecordValidatorAccount(),
      new ScvAccountMatcher(SOURCE_SYSTEM),
      new ScvAccountSelector()
    );
    return surs;
  }
  private static ScvUidResolutionService getSurs(
    Map<String, String> sourceRecordIdToParentUid
  ) {
    ScvUidResolutionService surs = new ScvUidResolutionService(
      getScvRecordValidatorContact(),
      new ScvContactMatcher(sourceRecordIdToParentUid, SOURCE_SYSTEM),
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
      Contact.Email,
      new Set<SObjectField>{ Contact.LastName, Contact.Email },
      new Map<SObjectField, ScvRecordError.Type>{
        Contact.Email => ScvRecordError.Type.NO_CON_EMAIL,
        Contact.LastName => ScvRecordError.Type.NO_CON_NAME
      }
    );
  }

  private static id getPersonAccountRtId() {
    Id result = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('PersonAccount')
      .getRecordTypeId();
    return result;
  }
}
