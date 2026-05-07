@SuppressWarnings('PMD.ExcessivePublicCount') //Test class
@IsTest
public with sharing class ScvAccountMatcherTest {
  private static final String ACC_NAME1 = 'Account1';
  private static final String ACC_NAME2 = 'Account2';
  private static final String ACC_NAME3 = 'Account3';
  private static final String ACC_NAME4 = 'Account4';
  private static final String ACC_NAME5 = 'Account5';
  private static final String ACC_NAME_CASE_MIXED = 'tEsT aCcOuNt 1';
  private static final String ACC_NAME_CASE_LOWER = 'test account 1';
  private static final String ACC_NAME_CASE_UPPER = 'TEST ACCOUNT 1';
  private static final String ACC_NAME_CASE_HYBRID = 'TEST account 1';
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
  private static final string ACC_NUM1 = '1234567890';
  private static final string ACC_NUM2 = '111213141516171819';
  private static final string ACC_NUM3 = '42';
  private static final string UID1 = 'IUKO-000014';
  private static final string UID2 = 'IUKO-008714';
  private static final string MOCK_ACCOUNT_STR =
    '{"attributes":{"type":"Account","url":"/services/data/v65.0/sobjects/Account/001Pt00000ADuYyIAL"},"Id":"' +
    ACC_ID1 +
    '","Name":"' +
    ACC_NAME1 +
    '","AccountSource__c":"' +
    ACC_ID1 +
    '","SCV_UID__c":"' +
    UID1 +
    '","RecordTypeId":"01258000000TcoEAAS"}';
  private static final string MOCK_ACCOUNT_STR2 =
    '{"attributes":{"type":"Account","url":"/services/data/v65.0/sobjects/Account/001Pt00000ADuYyIAL"},"Id":"' +
    ACC_ID2 +
    '","Name":"' +
    ACC_NAME2 +
    '","SCV_UID__c":"' +
    UID2 +
    '","RecordTypeId":"01258000000TcoEAAS"}';
  private static final string MOCK_ACCOUNT_STR_WITH_ACC_NUM =
    '{"attributes":{"type":"Account","url":"/services/data/v65.0/sobjects/Account/001Pt00000ADuYyIAL"},"Id":"' +
    ACC_ID1 +
    '","Name":"' +
    ACC_NAME1 +
    '","AccountNumber":"' +
    ACC_NUM1 +
    '","SCV_UID__c":"' +
    UID1 +
    '","RecordTypeId":"01258000000TcoEAAS"}';

  @IsTest
  public static void itShouldRetrieveSuppliedExistingAccounts() {
    //GIVEN - a list of mock accounts
    List<Account> accs = new List<Account>{
      new Account(Id = ACC_ID1, Name = 'Valid Account1'),
      new Account(Id = ACC_ID2, Name = 'Valid Account2')
    };

    //WHEN - getExistingAccounts is called
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(accs);

    //THEN - the mocked accounts are returned
    List<Account> existingAccounts = matcher.getExistingAccounts(
      new Set<String>(),
      new Set<String>()
    );
    Assert.areEqual(
      2,
      existingAccounts.size(),
      'Only 2 accounts should be returned'
    );
    Assert.areEqual(
      ACC_ID1,
      existingAccounts[0].Id,
      'Account 1 should be returned'
    );
    Assert.areEqual(
      ACC_ID2,
      existingAccounts[1].Id,
      'Account 2 should be returned'
    );
  }

  @IsTest
  public static void itShouldGetExistingAccountsInCorrectOrder() {
    //GIVEN - accounts
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(Name = ACC_NAME1);
    Account acc2 = new Account(Name = ACC_NAME2);
    Account acc3 = new Account(Name = ACC_NAME3); //non-retrieved record
    Account acc4 = new Account(Name = ACC_NAME4);

    insert new List<Account>{ acc2, acc3, acc4, acc1 };

    DateTime acc1CreatedDate = DateTime.now(); //newest record
    DateTime acc2CreatedDate = DateTime.now().addDays(-15); //oldest record
    DateTime acc3CreatedDate = DateTime.now().addDays(-10);
    DateTime acc4CreatedDate = DateTime.now().addDays(-5);

    Test.setCreatedDate(acc1.Id, acc1CreatedDate);
    Test.setCreatedDate(acc2.Id, acc2CreatedDate);
    Test.setCreatedDate(acc3.Id, acc3CreatedDate);
    Test.setCreatedDate(acc4.Id, acc4CreatedDate);

    //WHEN - getExistingAccounts is called
    List<Account> existingAccounts;
    ScvAccountMatcher matcher = getAccountMatcher();
    System.runAs(testUser) {
      existingAccounts = matcher.getExistingAccounts(
        new Set<String>{ ACC_NAME1, ACC_NAME2, ACC_NAME4 },
        new Set<String>()
      );
    }

    //THEN - the accounts are returned in the expected order
    Assert.areEqual(
      3,
      existingAccounts.size(),
      'Only 3 accounts should be returned'
    );

    Assert.areEqual(
      acc2.Id,
      existingAccounts[0].Id,
      'Oldest record - expected first retrieved record to be: ' + acc2.Id + ''
    );
    Assert.areEqual(
      acc4.Id,
      existingAccounts[1].Id,
      'Mid record - expected second retrieved record to be: ' + acc4.Id + ''
    );
    Assert.areEqual(
      acc1.Id,
      existingAccounts[2].Id,
      'Newest record - expected final retrieved record to be: ' + acc1.Id + ''
    );
  }

  @IsTest
  public static void itShouldStripDupeValueDuplicateName() {
    //GIVEN - an ivalid account
    List<Account> accs = new List<Account>{
      new Account(Id = ACC_ID1, Name = 'Valid Account'),
      new Account(Id = ACC_ID2, Name = 'Valid Account')
    };

    //WHEN - getValidAccounts is called
    ScvAccountMatcher matcher = getAccountMatcher();
    List<Account> validAccs = matcher.preprocessAccounts(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(1, validAccs.size(), 'Only 1 account should be returned');
    Assert.areEqual(ACC_ID1, validAccs[0].Id, 'Account 1 should be returned');
  }

  @IsTest
  public static void itShouldStripDupeValueDuplicateAccountNumber() {
    //GIVEN - an ivalid account
    List<Account> accs = new List<Account>{
      new Account(
        Id = ACC_ID1,
        Name = 'Valid Account1',
        AccountNumber = ACC_NUM1
      ),
      new Account(
        Id = ACC_ID2,
        Name = 'Valid Account2',
        AccountNumber = ACC_NUM1
      )
    };

    //WHEN - getValidAccounts is called
    ScvAccountMatcher matcher = getAccountMatcher();
    List<Account> validAccs = matcher.preprocessAccounts(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(1, validAccs.size(), 'Only 1 account should be returned');
    Assert.areEqual(ACC_ID1, validAccs[0].Id, 'Account 1 should be returned');
  }

  @IsTest
  public static void itShouldPopulateLinkagesDuplicateNameAndAccountNumber() {
    //GIVEN
    Account acc1 = new Account(Id = ACC_ID1, Name = ACC_NAME1);
    Account acc2 = new Account(Id = ACC_ID2, Name = ACC_NAME2);
    //dupe account (name)
    Account acc3 = new Account(Id = ACC_ID3, Name = ACC_NAME2);
    //
    Account acc4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME4,
      AccountNumber = ACC_NUM1
    );
    //dupe account number, but unique name
    Account acc5 = new Account(
      Id = ACC_ID5,
      Name = ACC_NAME5,
      AccountNumber = ACC_NUM1
    );
    //

    List<Account> accs = new List<Account>{ acc1, acc2, acc3, acc4, acc5 };

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.populateLinkages(accs);

    //THEN
    //ACC1
    Assert.isTrue(
      matcher.accountNameToUid.containsKey(ACC_NAME1.toLowerCase()),
      'Account 1 should be in the map'
    );
    Assert.isTrue(
      matcher.accountNameToMasterCrmId.containsKey(ACC_NAME1.toLowerCase()),
      'Account 1 should be in the map'
    );
    Assert.areEqual(
      ACC_ID1,
      matcher.accountNameToMasterCrmId.get(ACC_NAME1.toLowerCase()),
      'Account 1 should be in the map'
    );
    //ACC2
    Assert.isTrue(
      matcher.accountNameToUid.containsKey(ACC_NAME2.toLowerCase()),
      'Account 2 should be in the map'
    );
    Assert.areEqual(
      ACC_ID2,
      matcher.accountNameToMasterCrmId.get(ACC_NAME2.toLowerCase()),
      'Account 2 should be in the map'
    );
    //ACC3 - dupe Name
    Assert.isFalse(
      matcher.accountNameToUid.containsKey(ACC_NAME3.toLowerCase()),
      'Account 3 should not be in the map'
    );
    //ACC4
    Assert.isTrue(
      matcher.accountNameToUid.containsKey(ACC_NAME4.toLowerCase()),
      'Account 4 should be in the map'
    );
    Assert.isTrue(
      matcher.companyNumberToUid.containsKey(ACC_NUM1.toLowerCase()),
      'Account 4 should be in the map'
    );
    Assert.areEqual(
      ACC_ID4,
      matcher.accountNameToMasterCrmId.get(ACC_NAME4.toLowerCase()),
      'Account 4 should be in the map'
    );
    //ACC5 - dupe AccountNumber, unique name
    Assert.isTrue(
      matcher.accountNameToUid.containsKey(ACC_NAME5.toLowerCase()),
      'This account name is unique and should be in the map'
    );
    Assert.areEqual(
      ACC_ID2,
      matcher.accountNameToMasterCrmId.get(ACC_NAME2.toLowerCase()),
      'The oldest record for this account name should be returned'
    );
    Assert.areEqual(
      ACC_ID4,
      matcher.accountNameToMasterCrmId.get(ACC_NAME4.toLowerCase()),
      'The oldest record for this account name should be returned'
    );
    Assert.areEqual(
      ACC_ID5,
      matcher.accountNameToMasterCrmId.get(ACC_NAME5.toLowerCase()),
      'The oldest record for this account name should be returned'
    );
    Assert.areEqual(
      ACC_ID4,
      matcher.companyNumberToMasterCrmId.get(ACC_NUM1.toLowerCase()),
      'The oldest record for this account number should be returned'
    );
  }

  @IsTest
  public static void itShouldPopulateLinkagesDupesAndOrdering() {
    //GIVEN
    Account acc1 = new Account(Id = ACC_ID1, Name = ACC_NAME1); //oldest ACC_NAME1
    Account acc2 = new Account(Id = ACC_ID2, Name = ACC_NAME1); // DUPE filtered out
    Account acc3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1
    ); //oldest ACC_NUM1
    Account acc4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME2,
      AccountNumber = ACC_NUM1
    ); //oldest ACC_NAME2
    Account acc5 = new Account(
      Id = ACC_ID5,
      Name = ACC_NAME2,
      AccountNumber = ACC_NUM1
    ); // DUPE filtered out

    List<Account> accs = new List<Account>{ acc1, acc2, acc3, acc4, acc5 };

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.populateLinkages(accs);

    //THEN
    //Company number/Account Number
    Assert.isTrue(
      matcher.companyNumberToMasterCrmId.containsKey(ACC_NUM1),
      'This company number should be in the map'
    );
    Assert.areEqual(
      ACC_ID3,
      matcher.companyNumberToMasterCrmId.get(ACC_NUM1),
      'This company number should resolve to the oldest record with this number'
    );
    //Name: ACC_NAME1
    Assert.isTrue(
      matcher.accountNameToMasterCrmId.containsKey(ACC_NAME1.toLowerCase()),
      'This company name should be in the map'
    );
    Assert.areEqual(
      ACC_ID1,
      matcher.accountNameToMasterCrmId.get(ACC_NAME1.toLowerCase()),
      'This company name should resolve to the oldest record with this name'
    );
    //Name: ACC_NAME2
    Assert.isTrue(
      matcher.accountNameToMasterCrmId.containsKey(ACC_NAME2.toLowerCase()),
      'This company name should be in the map'
    );
    Assert.areEqual(
      ACC_ID4,
      matcher.accountNameToMasterCrmId.get(ACC_NAME2.toLowerCase()),
      'This company name should resolve to the oldest record with this name'
    );
  }

  @IsTest
  public static void itShouldReturnNoMatchOnName() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountSource__c = ACC_ID1
    );

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    List<Account> accsToCreate;
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      matcher.processRecords(new List<Account>{ acc1 });
      accsToCreate = matcher.getRecordsToCreate();
      results = matcher.getChildIdToResolutionResults().values();
    }

    //THEN
    //Check accounts to create
    Assert.areEqual(1, accsToCreate.size(), '1 account should be returned');
    Assert.areEqual(
      ACC_NAME1,
      accsToCreate[0].Name,
      'The correct name should be returned'
    );
    Assert.isNull(
      accsToCreate[0].Id,
      'Accounts to create should not have an Id'
    );

    //Check Resolution result
    Assert.areEqual(
      0,
      results.size(),
      'No matches at this step of processing, so no resolution results are expected'
    );
  }
  @IsTest
  public static void itShouldReturnNoMatchOnNameNoPerms() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithNoPerms();
    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountSource__c = ACC_ID1
    );

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    List<ScvResolutionResult> results;
    List<Account> accsToCreate;
    Exception expectedException;
    try {
      System.runAs(testUser) {
        matcher.processRecords(new List<Account>{ acc1 });
        accsToCreate = matcher.getRecordsToCreate();
        results = matcher.getChildIdToResolutionResults().values();
      }
    } catch (Exception e) {
      expectedException = e;
    }

    //THEN
    Assert.isNotNull(
      expectedException,
      'A user with no SCV perms should cause an exception to be thrown'
    );
  }

  @IsTest
  public static void itShouldReturnNoMatchOnAccountNumber() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID1
    );

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    List<Account> accsToCreate;
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      matcher.processRecords(new List<Account>{ acc1 });
      accsToCreate = matcher.getRecordsToCreate();
      results = matcher.getChildIdToResolutionResults().values();
    }

    //THEN
    //Check accounts to create
    Assert.areEqual(1, accsToCreate.size(), '1 account should be returned');
    Assert.areEqual(
      ACC_NAME1,
      accsToCreate[0].Name,
      'The correct name should be returned'
    );
    Assert.areEqual(
      ACC_NUM1,
      accsToCreate[0].AccountNumber,
      'The correct account number should be returned'
    );
    Assert.isNull(
      accsToCreate[0].Id,
      'Accounts to create should not have an Id'
    );

    //Check Resolution result
    Assert.areEqual(
      0,
      results.size(),
      'No matches at this step of processing, so no resolution results are expected'
    );
  }

  @IsTest
  public static void itShouldReturnMatchOnName() {
    //GIVEN
    //An existing account
    Account acc1 = (Account) JSON.deserialize(MOCK_ACCOUNT_STR, Account.class);
    List<Account> existingAccounts = new List<Account>{ acc1 };

    Account acc1b = new Account(
      Id = ACC_ID2, //simulates the source system having a different id
      Name = ACC_NAME1, //match key,
      AccountSource__c = ACC_ID2
    );

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(existingAccounts); //mock the db query result
    matcher.processRecords(new List<Account>{ acc1b });
    List<Account> accsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();

    //THEN
    //Check accounts to create
    Assert.areEqual(0, accsToCreate.size(), 'No accounts should be returned');

    //Check Resolution result
    Assert.areEqual(1, results.size(), '1 matched record is expected');

    Assert.areEqual(
      ACC_ID2,
      results[0].Id,
      'The correct Id should be returned'
    );
    Assert.areEqual(
      ACC_ID1,
      results[0].masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      UID1,
      results[0].resolvedRecordUid,
      'The Uid should match the expected value'
    );
    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldReturnMatchOnAccountNumber() {
    //GIVEN
    //An existing account
    Account acc1 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR_WITH_ACC_NUM,
      Account.class
    );
    List<Account> existingAccounts = new List<Account>{ acc1 };

    Account acc1b = new Account(
      Id = ACC_ID2, //simulates the source system having a different id
      Name = ACC_NAME1,
      AccountNumber = ACC_NUM1, //match key
      AccountSource__c = ACC_ID2
    );

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(existingAccounts); //mock the db query result
    matcher.processRecords(new List<Account>{ acc1b });
    List<Account> accsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();

    //THEN
    //Check accounts to create
    Assert.areEqual(0, accsToCreate.size(), 'No accounts should be returned');

    //Check Resolution result
    Assert.areEqual(1, results.size(), '1 matched record is expected');

    Assert.areEqual(
      ACC_ID2,
      results[0].Id,
      'The correct Id should be returned'
    );
    Assert.areEqual(
      ACC_ID1,
      results[0].masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      UID1,
      results[0].resolvedRecordUid,
      'The Uid should match the expected value'
    );
    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldGetSObjectType() {
    Assert.areEqual(
      Account.SObjectType,
      getAccountMatcher().getSObjectType(),
      'The expected type should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive1() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_LOWER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_MIXED,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive2() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_UPPER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_MIXED,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive3() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_HYBRID
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_MIXED,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive4() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_MIXED
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_MIXED,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive5() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_MIXED
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_LOWER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive6() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_LOWER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_LOWER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive7() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_UPPER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_LOWER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive8() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_HYBRID
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_LOWER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive9() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_MIXED
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_UPPER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive10() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_LOWER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_UPPER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive11() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_UPPER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_UPPER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive12() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_HYBRID
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_UPPER,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive13() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_MIXED
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_HYBRID,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive14() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_LOWER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_HYBRID,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive15() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_UPPER
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_HYBRID,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }
  @IsTest
  public static void itShouldMatchAccountNameCaseInsenstive16() {
    //GIVEN - an existing account
    Account existingAccount = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME_CASE_HYBRID
    );
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_HYBRID,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(new List<Account>{ existingAccount });
    matcher.processRecords(new List<Account>{ serviceAccount });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - the account is matched
    Assert.areEqual(
      0,
      accountsToCreate.size(),
      'No accounts should be created'
    );
    Assert.areEqual(1, resolutionResults.size(), '1 account should be matched');
    Assert.areEqual(
      existingAccount.Id,
      resolutionResults[0].masterCrmId,
      'The masterCrmId should match the existing account'
    );
    Assert.areEqual(
      serviceAccount.Id,
      resolutionResults[0].Id,
      'The Id should match the service account'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldPreserveAccountNameCase() {
    //GIVEN - a service account
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account serviceAccount = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME_CASE_HYBRID,
      AccountSource__c = ACC_ID2
    );

    //WHEN - an account is sent to the service
    ScvAccountMatcher matcher = getAccountMatcher();
    List<Account> accountsToCreate;
    List<ScvResolutionResult> resolutionResults;
    System.runAs(testUser) {
      matcher.processRecords(new List<Account>{ serviceAccount });
      accountsToCreate = matcher.getRecordsToCreate();
      resolutionResults = matcher.getChildIdToResolutionResults().values();
    }

    //THEN - the account is matched
    Assert.areEqual(1, accountsToCreate.size(), '1 account should be created');
    Assert.areEqual(
      0,
      resolutionResults.size(),
      '0 accounts should be matched'
    );
    Assert.areEqual(
      ACC_NAME_CASE_HYBRID,
      accountsToCreate[0].Name,
      'The original account name capitalisation should be preserved throughout the matching process'
    );
  }

  @IsTest
  public static void itShouldPreprocessAccountsEmptyStringCompanyRegNumber() {
    //GIVEN
    Account account1 = new Account(
      Id = ACC_ID1,
      Name = ACC_NAME1,
      AccountNumber = '',
      AccountSource__c = ACC_ID1
    );
    Account account2 = new Account(
      Id = ACC_ID2,
      Name = ACC_NAME2,
      AccountSource__c = ACC_ID2
    );

    Account account3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM1,
      AccountSource__c = ACC_ID3
    );
    Account account4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME4,
      AccountNumber = '',
      AccountSource__c = ACC_ID4
    );
    List<Account> accs = new List<Account>{
      account1,
      account2,
      account3,
      account4
    };

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    List<Account> preprocessedAccounts = matcher.preprocessAccounts(accs);

    //THEN
    Assert.areEqual(
      4,
      preprocessedAccounts.size(),
      '4 accounts should be returned'
    );
    Assert.isTrue(
      matcher.companyNumberToSourceId.containsKey(ACC_NUM1),
      'Company number should be in the map'
    );

    Assert.isTrue(
      matcher.accountNameToSourceId.containsKey(ACC_NAME1.toLowerCase()),
      'Account name should be in the map'
    );
    Assert.isTrue(
      matcher.accountNameToSourceId.containsKey(ACC_NAME2.toLowerCase()),
      'Account name should be in the map'
    );
    Assert.isTrue(
      matcher.accountNameToSourceId.containsKey(ACC_NAME3.toLowerCase()),
      'Account name should be in the map'
    );

    Assert.areEqual(
      4,
      matcher.accountNameToSourceId.size(),
      '4 account name keys should be present'
    );
    Assert.isTrue(
      matcher.accountNameToSourceId.containsKey(ACC_NAME4.toLowerCase()),
      'Account name should be in the map'
    );
    Assert.areEqual(
      0,
      matcher.getChildIdToResolutionResults().size(),
      'No resolution results should be returned'
    );
    Assert.areEqual(
      1,
      matcher.companyNumberToSourceId.size(),
      '1 company number key should be present'
    );
    Assert.isFalse(
      matcher.companyNumberToSourceId.containsKey(''),
      'Empty company number should not be in the map'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateAccountNamesForExistingRecords() {
    //GIVEN - two existing accounts
    Account account1 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR,
      Account.class
    );
    account1.Id = ACC_ID1;
    account1.Name = ACC_NAME1;
    account1.AccountNumber = ACC_NUM1;

    Account account2 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR2,
      Account.class
    );
    account2.Id = ACC_ID2;
    account2.Name = ACC_NAME2;
    account2.AccountNumber = ACC_NUM2;

    List<Account> existingAccounts = new List<Account>{ account1, account2 };

    //And two service accounts with duplicate name
    Account account3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME1,
      AccountSource__c = ACC_ID3
    );
    Account account4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME1,
      AccountSource__c = ACC_ID4
    );

    //WHEN - the service is called with the service accounds
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(existingAccounts);
    matcher.processRecords(new List<Account>{ account3, account4 });
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - two UID resolution results are returned (no errors)
    Assert.areEqual(0, accountsToCreate.size(), 'No records should be created');
    Assert.areEqual(
      2,
      resolutionResults.size(),
      '2 resolution results should be returned'
    );
    //service account 1
    Assert.areEqual(
      ACC_ID3,
      resolutionResults[0].Id,
      'Account 3 should have a result'
    );
    Assert.areEqual(
      ACC_ID1,
      resolutionResults[0].masterCrmId,
      'Account 1 id should be the mastercrmid'
    );
    Assert.areEqual(
      UID1,
      resolutionResults[0].resolvedRecordUid,
      'Account 1\'s  uid should be the resolvedRecordUid'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
    //service account 2
    Assert.areEqual(
      ACC_ID4,
      resolutionResults[1].Id,
      'Account 4 should have a result'
    );
    Assert.areEqual(
      ACC_ID1,
      resolutionResults[1].masterCrmId,
      'Account 1 id should be the mastercrmid'
    );
    Assert.areEqual(
      UID1,
      resolutionResults[1].resolvedRecordUid,
      'Account 1\'s  uid should be the resolvedRecordUid'
    );
    Assert.areEqual(
      0,
      resolutionResults[1].recordErrors.size(),
      'No record errors should be returned'
    );
    Assert.isTrue(
      matcher.duplicateRecordIdToRecord.isEmpty(),
      'No duplicate accounts should remain'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateAccountNumbersForExistingRecords() {
    //GIVEN - two existing accounts
    Account account1 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR,
      Account.class
    );
    account1.Id = ACC_ID1;
    account1.Name = ACC_NAME1;
    account1.AccountNumber = ACC_NUM1;

    Account account2 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR2,
      Account.class
    );
    account2.Id = ACC_ID2;
    account2.Name = ACC_NAME2;
    account2.AccountNumber = ACC_NUM2;

    List<Account> existingAccounts = new List<Account>{ account1, account2 };

    //And two service accounts with duplicate account number
    Account account3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM2,
      AccountSource__c = ACC_ID3
    );
    Account account4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME4,
      AccountNumber = ACC_NUM2,
      AccountSource__c = ACC_ID4
    );

    //WHEN - the service is called with the service accounds
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(existingAccounts);
    matcher.processRecords(new List<Account>{ account3, account4 });
    List<Account> recordsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - two UID resolution results are returned (no errors)
    Assert.areEqual(0, recordsToCreate.size(), 'No records should be created');
    Assert.areEqual(
      2,
      resolutionResults.size(),
      '2 resolution results should be returned'
    );
    //service account 1
    Assert.areEqual(
      ACC_ID3,
      resolutionResults[0].Id,
      'Account 3 should have a result'
    );
    Assert.areEqual(
      ACC_ID2,
      resolutionResults[0].masterCrmId,
      'Account 1 id should be the mastercrmid'
    );
    Assert.areEqual(
      UID2,
      resolutionResults[0].resolvedRecordUid,
      'Account 1\'s  uid should be the resolvedRecordUid'
    );
    Assert.areEqual(
      0,
      resolutionResults[0].recordErrors.size(),
      'No record errors should be returned'
    );
    //service account 2
    Assert.areEqual(
      ACC_ID4,
      resolutionResults[1].Id,
      'Account 4 should have a result'
    );
    Assert.areEqual(
      ACC_ID2,
      resolutionResults[1].masterCrmId,
      'Account 1 id should be the mastercrmid'
    );
    Assert.areEqual(
      UID2,
      resolutionResults[1].resolvedRecordUid,
      'Account 1\'s  uid should be the resolvedRecordUid'
    );
    Assert.areEqual(
      0,
      resolutionResults[1].recordErrors.size(),
      'No record errors should be returned'
    );
    Assert.isTrue(
      matcher.duplicateRecordIdToRecord.isEmpty(),
      'No duplicate accounts should remain'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateAccountNumbersFoCreatingRecords() {
    //GIVEN - two existing accounts
    Account account1 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR,
      Account.class
    );
    account1.Id = ACC_ID1;
    account1.Name = ACC_NAME1;
    account1.AccountNumber = ACC_NUM1;

    List<Account> existingAccounts = new List<Account>{ account1 };

    //And two service accounts with duplicate account number
    Account account3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM2,
      AccountSource__c = ACC_ID3
    );
    Account account4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME4,
      AccountNumber = ACC_NUM2,
      AccountSource__c = ACC_ID4
    );

    //WHEN - the service is called with the service accounds
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(existingAccounts);
    matcher.processRecords(new List<Account>{ account3, account4 });
    List<Account> recordsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - 1 record is returned to create, 1 record is a dupe
    Assert.areEqual(1, recordsToCreate.size(), 'One record should be created');
    Assert.areEqual(
      ACC_NAME3,
      recordsToCreate[0].Name,
      'One record should be created'
    );
    Assert.areEqual(
      0,
      resolutionResults.size(),
      '0 resolution results should be returned'
    );
    Assert.isTrue(
      matcher.duplicateRecordIdToRecord.containsKey(ACC_ID4),
      'Duplicate account should be in the map'
    );
  }

  @IsTest
  public static void itShouldHandleDuplicateAccountNameFoCreatingRecords() {
    //GIVEN - two existing accounts
    Account account1 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR,
      Account.class
    );
    account1.Id = ACC_ID1;
    account1.Name = ACC_NAME1;
    account1.AccountNumber = ACC_NUM1;

    List<Account> existingAccounts = new List<Account>{ account1 };

    //And two service accounts with duplicate account number
    Account account3 = new Account(
      Id = ACC_ID3,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM2,
      AccountSource__c = ACC_ID3
    );
    Account account4 = new Account(
      Id = ACC_ID4,
      Name = ACC_NAME3,
      AccountNumber = ACC_NUM3,
      AccountSource__c = ACC_ID4
    );

    //WHEN - the service is called with the service accounds
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.setExistingRecords(existingAccounts);
    matcher.processRecords(new List<Account>{ account3, account4 });
    List<Account> recordsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
      .values();

    //THEN - 1 record is returned to create, 1 record is a dupe
    Assert.areEqual(1, recordsToCreate.size(), 'One record should be created');
    Assert.areEqual(
      ACC_NUM2,
      recordsToCreate[0].AccountNumber,
      'One record should be created'
    );
    Assert.areEqual(
      0,
      resolutionResults.size(),
      '0 resolution results should be returned'
    );
    Assert.isTrue(
      matcher.duplicateRecordIdToRecord.containsKey(ACC_ID4),
      'Duplicate account should be in the map'
    );
  }

  @IsTest
  public static void itShouldCreateAccountsThatCanBeInsertedIntegration() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    /// a service account that doesn't match to db
    Account acc1 = new Account(
      Id = ACC_ID1,
      AccountSource__c = ACC_ID1,
      Name = ACC_NAME1
    );

    //WHEN
    ScvAccountMatcher matcher = getAccountMatcher();
    List<ScvResolutionResult> resolutionResults;
    System.runAs(testUser) {
      matcher.processRecords(new List<Account>{ acc1 });
      resolutionResults = matcher.getChildIdToResolutionResults().values();
    }

    Assert.areEqual(
      0,
      resolutionResults.size(),
      'No resolution results are expected'
    );
    List<Account> accountsToCreate = matcher.getRecordsToCreate();
    Assert.areEqual(
      1,
      accountsToCreate.size(),
      '1 account to create is expected'
    );
    Exception actualException;
    try {
      insert accountsToCreate;
    } catch (Exception e) {
      actualException = e;
    }

    //THEN
    Assert.isNull(
      actualException,
      'The matcher must produce creation records that can be inserted into the database: ' +
      actualException?.getDmlMessage(0)
    );
  }
  //UTILS
  private static ScvAccountMatcher getAccountMatcher() {
    return new ScvAccountMatcher(ScvSourceSystem.BG);
  }
}
