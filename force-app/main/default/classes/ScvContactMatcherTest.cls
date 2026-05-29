@IsTest
public with sharing class ScvContactMatcherTest {
  private static final String CONTACT_NAME1 = 'Test Contact 1';
  private static final String CONTACT_NAME2 = 'Test Contact 2';
  private static final String CONTACT_NAME3 = 'Test Contact 3';
  private static final String CONTACT_NAME4 = 'Test Contact 4';
  private static final String CONTACT_NAME5 = 'Test Contact 5';
  private static final String CONTACT_NAME6 = 'Test Contact 6';
  private static final String CONTACT_EMAIL1 = 'test1@test.com';
  private static final String CONTACT_EMAIL2 = 'test2@test.com';
  private static final String CONTACT_EMAIL3 = 'test3@test.com';
  private static final String CONTACT_EMAIL4 = 'test4@test.com';
  private static final String CONTACT_EMAIL5 = 'test5@test.com';
  private static final String CONTACT_EMAIL6 = 'test6@test.com';
  private static final String CONTACT_EMAIL7 = 'test7@test.com';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID1 = '003Pt00000VyA0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID2 = '003Pt00000VyB0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID3 = '003Pt00000VyC0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID4 = '003Pt00000VyD0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID5 = '003Pt00000VyE0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID6 = '003Pt00000VyF0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID7 = '003Pt00000VyG0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID8 = '003Pt00000VyH0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID9 = '003Pt00000VyI0HIAV';
  private static final String ACC_NAME1 = 'Account1';
  private static final String ACC_NAME2 = 'Account2';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID2 = '001Pt00000AEuYyIAL';
  private static final String ACCOUNT_UID1 = 'IUKO-000001';
  private static final String ACCOUNT_UID2 = 'IUKO-000002';
  private static final String CONTACT_UID1 = 'IUKP-000001';
  private static final String CONTACT_UID2 = 'IUKP-000002';
  private static final String CONTACT_UID3 = 'IUKP-000003';
  private static final String CONTACT_UID4 = 'IUKP-000004';
  private static final String CONTACT_UID5 = 'IUKP-000005';
  private static final String CONTACT_UID6 = 'IUKP-000006';
  private static final string MOCK_ACCOUNT_STR =
    '{"attributes":{"type":"Account","url":"/services/data/v65.0/sobjects/Account/001Pt00000ADuYyIAL"},"Id":"' +
    ACC_ID1 +
    '","Name":"' +
    ACC_NAME1 +
    '","SCV_UID__c":"' +
    ACCOUNT_UID1 +
    '","RecordTypeId":"01258000000TcoEAAS"}';
  private static final string MOCK_ACCOUNT_STR2 =
    '{"attributes":{"type":"Account","url":"/services/data/v65.0/sobjects/Account/001Pt00000ADuYyIAL"},"Id":"' +
    ACC_ID2 +
    '","Name":"' +
    ACC_NAME2 +
    '","SCV_UID__c":"' +
    ACCOUNT_UID2 +
    '","RecordTypeId":"01258000000TcoEAAS"}';
  private static final string MOCK_CONTACT_STR1 =
    '{"attributes":{"type":"Contact","url":"/services/data/v66.0/sobjects/Contact/003Pt00000Wr57HIAR"},"Id":"' +
    CONTACT_ID1 +
    '","ContactSource__c":"' +
    CONTACT_ID1 +
    '","LastName":"' +
    CONTACT_NAME1 +
    '","Email":"' +
    CONTACT_EMAIL1 +
    '","SCV_UID__c":"' +
    CONTACT_UID1 +
    '","AccountId":"' +
    ACC_ID1 +
    '","Account":{"attributes":{"type":"Account","url":"/services/data/v66.0/sobjects/Account/001Pt00000XDuYyIAL"},"Id":"' +
    ACC_ID1 +
    '","SCV_UID__c":"' +
    ACCOUNT_UID1 +
    '"}}';

  @IsTest
  public static void itShouldMatchToContact() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Contact con1 = (Contact) JSON.deserialize(MOCK_CONTACT_STR1, Contact.class);
    Contact con1a = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1
    );

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    List<Contact> contactsToCreate;
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      matcher.setExistingRecords(new List<Contact>{ con1 });
      matcher.processRecords(new List<Contact>{ con1a });
      contactsToCreate = matcher.getRecordsToCreate();
      results = matcher.getChildIdToResolutionResults().values();
    }

    //THEN
    Assert.areEqual(
      0,
      contactsToCreate.size(),
      'No contacts should be returned'
    );
    Assert.areEqual(1, results.size(), '1 matched record is expected');
    Assert.areEqual(
      CONTACT_ID2,
      results[0].Id,
      'The correct Id should be returned'
    );
    Assert.areEqual(
      CONTACT_ID1,
      results[0].masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @IsTest
  public static void itShouldMatchToContactNoPerms() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithNoPerms();
    Contact con1 = (Contact) JSON.deserialize(MOCK_CONTACT_STR1, Contact.class);
    Contact con1a = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1
    );

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    List<Contact> contactsToCreate;
    List<ScvResolutionResult> results;
    Exception expectedException;
    try {
      System.runAs(testUser) {
        matcher.setExistingRecords(new List<Contact>{ con1 });
        matcher.processRecords(new List<Contact>{ con1a });
        contactsToCreate = matcher.getRecordsToCreate();
        results = matcher.getChildIdToResolutionResults().values();
      }
    } catch (Exception e) {
      expectedException = e;
    }

    //THEN
    Assert.isNotNull(
      expectedException,
      'A user with no SCV perms should encounter an exception when running the service'
    );
  }

  @IsTest
  public static void itShouldNotMatchToContact() {
    //GIVEN
    Map<String, String> sourceRecordIdToParentUid = new Map<String, String>{
      CONTACT_ID1 => ACCOUNT_UID1,
      CONTACT_ID2 => ACCOUNT_UID1
    };
    List<Account> parentAccounts = new List<Account>{
      (Account) JSON.deserialize(MOCK_ACCOUNT_STR, Account.class)
    };
    Contact con1 = new Contact(
      Id = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );
    Contact con1a = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL2
    );

    //WHEN
    ScvContactMatcher matcher = getContactMatcher(sourceRecordIdToParentUid);
    matcher.parentAccounts = parentAccounts;
    matcher.setExistingRecords(new List<Contact>{ con1 });
    matcher.processRecords(new List<Contact>{ con1a });
    List<Contact> contactsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();

    //THEN
    Assert.areEqual(1, contactsToCreate.size(), '1 contact should be returned');
    Assert.isNull(
      contactsToCreate[0].Id,
      'The contact Id should be null to prepare for an insert'
    );
    Assert.areEqual(
      CONTACT_NAME2,
      contactsToCreate[0].LastName,
      'The correct LastName should be returned'
    );
    Assert.areEqual(
      CONTACT_EMAIL2,
      contactsToCreate[0].Email,
      'The correct Email should be returned'
    );
    Assert.areEqual(0, results.size(), '0 matched record is expected');
  }

  @SuppressWarnings('PMD.NcssCount') //Justification: test method
  @IsTest
  public static void itShouldMatchToMultipleContacts() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    // mock db records
    Account parentAccount = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR,
      Account.class
    );

    Contact con1 = getMockContact(
      parentAccount.Id,
      CONTACT_UID1,
      parentAccount.SCV_UID__c
    );
    con1.Id = CONTACT_ID1;
    con1.LastName = CONTACT_NAME1;
    con1.Email = CONTACT_EMAIL1;

    Contact con2 = getMockContact(
      parentAccount.Id,
      CONTACT_UID1,
      parentAccount.SCV_UID__c
    );
    con2.Id = CONTACT_ID2;
    con2.LastName = CONTACT_NAME2;
    con2.Email = CONTACT_EMAIL2;

    Contact con3 = getMockContact(
      parentAccount.Id,
      CONTACT_UID1,
      parentAccount.SCV_UID__c
    );
    con3.Id = CONTACT_ID3;
    con3.LastName = CONTACT_NAME3;
    con3.Email = CONTACT_EMAIL3;

    List<Contact> dbContacts = new List<Contact>{ con1, con2, con3 };

    //Source records
    Contact con1a = new Contact(
      Id = CONTACT_ID4,
      ContactSource__c = CONTACT_ID4,
      LastName = CONTACT_NAME4,
      Email = CONTACT_EMAIL1
    );
    Contact con2a = new Contact(
      Id = CONTACT_ID5,
      ContactSource__c = CONTACT_ID5,
      LastName = CONTACT_NAME5,
      Email = CONTACT_EMAIL2
    );
    Contact con3a = new Contact(
      Id = CONTACT_ID6,
      ContactSource__c = CONTACT_ID6,
      LastName = CONTACT_NAME6,
      Email = CONTACT_EMAIL3
    );

    List<Contact> sourceContacts = new List<Contact>{ con1a, con2a, con3a };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    List<Contact> contactsToCreate;
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      matcher.setExistingRecords(dbContacts);
      matcher.processRecords(sourceContacts);
      contactsToCreate = matcher.getRecordsToCreate();
      results = matcher.getChildIdToResolutionResults().values();
    }

    //THEN
    Map<Id, ScvResolutionResult> sourceIdToResolutionResult = new Map<Id, ScvResolutionResult>();
    for (ScvResolutionResult result : results) {
      sourceIdToResolutionResult.put(result.Id, result);
    }
    Assert.areEqual(
      0,
      contactsToCreate.size(),
      'No contacts should be returned'
    );
    Assert.areEqual(
      sourceContacts.size(),
      results.size(),
      'Source contact size should match result size in this case'
    );
    //Per record asserts
    Assert.isTrue(
      sourceIdToResolutionResult.containsKey(CONTACT_ID4),
      'This id should be in the results'
    );
    Assert.areEqual(
      CONTACT_ID1,
      sourceIdToResolutionResult.get(CONTACT_ID4).masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      0,
      sourceIdToResolutionResult.get(CONTACT_ID4).recordErrors.size(),
      'No record-level errors are expected'
    );
    Assert.isTrue(
      sourceIdToResolutionResult.containsKey(CONTACT_ID5),
      'This id should be in the results'
    );
    Assert.areEqual(
      CONTACT_ID2,
      sourceIdToResolutionResult.get(CONTACT_ID5).masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      0,
      sourceIdToResolutionResult.get(CONTACT_ID5).recordErrors.size(),
      'No record-level errors are expected'
    );
    Assert.isTrue(
      sourceIdToResolutionResult.containsKey(CONTACT_ID6),
      'This id should be in the results'
    );
    Assert.areEqual(
      CONTACT_ID3,
      sourceIdToResolutionResult.get(CONTACT_ID6).masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      0,
      sourceIdToResolutionResult.get(CONTACT_ID6).recordErrors.size(),
      'No record-level errors are expected'
    );

    Assert.areEqual(
      CONTACT_ID1,
      results[0].masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'No record errors should be returned'
    );
  }

  @SuppressWarnings('PMD.NcssCount') //Justification: test method
  @IsTest
  public static void itShouldMatchOrCreateMultipleContacts() {
    //GIVEN
    // mock db records
    //GIVEN
    Map<String, String> sourceRecordIdToParentUid = new Map<String, String>{
      CONTACT_ID4 => ACCOUNT_UID1,
      CONTACT_ID5 => ACCOUNT_UID1,
      CONTACT_ID6 => ACCOUNT_UID1,
      CONTACT_ID7 => ACCOUNT_UID1
    };
    Account parentAccount = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR,
      Account.class
    );
    Account parentAccount2 = (Account) JSON.deserialize(
      MOCK_ACCOUNT_STR2,
      Account.class
    );
    List<Account> parentAccounts = new List<Account>{ parentAccount };
    Contact con1 = getMockContact(
      parentAccount.Id,
      CONTACT_UID1,
      parentAccount.SCV_UID__c
    );
    con1.Id = CONTACT_ID1;
    con1.LastName = CONTACT_NAME1;
    con1.Email = CONTACT_EMAIL1;

    Contact con2 = getMockContact(
      parentAccount.Id,
      CONTACT_UID1,
      parentAccount.SCV_UID__c
    );
    con2.Id = CONTACT_ID2;
    con2.LastName = CONTACT_NAME2;
    con2.Email = CONTACT_EMAIL2;

    Contact con3 = getMockContact(
      parentAccount.Id,
      CONTACT_UID1,
      parentAccount.SCV_UID__c
    );
    con3.Id = CONTACT_ID3;
    con3.LastName = CONTACT_NAME3;
    con3.Email = CONTACT_EMAIL3;

    Contact con4 = getMockContact(
      parentAccount2.Id,
      CONTACT_UID1,
      parentAccount2.SCV_UID__c
    );
    con4.Id = CONTACT_ID8;
    con4.LastName = CONTACT_NAME6;
    con4.Email = CONTACT_EMAIL6;

    List<Contact> dbContacts = new List<Contact>{ con1, con2, con3, con4 };

    //Source records
    Contact con1a = new Contact( //match
      Id = CONTACT_ID4,
      ContactSource__c = CONTACT_ID4,
      LastName = CONTACT_NAME4,
      Email = CONTACT_EMAIL1,
      Account = parentAccount
    );
    Contact conZ = new Contact( //no-match => create
      Id = CONTACT_ID5,
      ContactSource__c = CONTACT_ID5,
      LastName = CONTACT_NAME5,
      Email = CONTACT_EMAIL4,
      Account = parentAccount
    );
    Contact con3a = new Contact( //match
      Id = CONTACT_ID6,
      ContactSource__c = CONTACT_ID6,
      LastName = CONTACT_NAME6,
      Email = CONTACT_EMAIL3,
      Account = parentAccount
    );
    Contact conZ2 = new Contact( //no-match => create
      Id = CONTACT_ID7,
      ContactSource__c = CONTACT_ID7,
      LastName = CONTACT_NAME6,
      Email = CONTACT_EMAIL5,
      Account = parentAccount
    );
    Contact conZ4 = new Contact( //no match, fail account resolution
      Id = CONTACT_ID9,
      ContactSource__c = CONTACT_ID9,
      LastName = CONTACT_NAME6,
      Email = CONTACT_EMAIL7,
      Account = parentAccount2
    );

    List<Contact> sourceContacts = new List<Contact>{
      con1a,
      conZ,
      con3a,
      conZ2,
      conZ4
    };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher(sourceRecordIdToParentUid);
    matcher.parentAccounts = parentAccounts;
    matcher.setExistingRecords(dbContacts);
    matcher.processRecords(sourceContacts);
    List<Contact> contactsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();

    //THEN
    Assert.areEqual(
      2,
      contactsToCreate.size(),
      '2 contacts should be returned for creation'
    );
    Assert.areEqual(
      3,
      results.size(),
      '2 contacts should be matched, 1 should fail to resolve on account'
    );
    //create lookups
    Map<Id, ScvResolutionResult> sourceIdToResolutionResult = new Map<Id, ScvResolutionResult>();
    for (ScvResolutionResult result : results) {
      sourceIdToResolutionResult.put(result.Id, result);
    }
    Map<String, Contact> emailToContact = new Map<String, Contact>();
    for (Contact con : contactsToCreate) {
      emailToContact.put(con.Email, con);
    }
    //

    //Per record asserts - results, matches
    Assert.isTrue(
      sourceIdToResolutionResult.containsKey(CONTACT_ID4),
      'This id should be in the match results'
    );
    Assert.isTrue(
      sourceIdToResolutionResult.containsKey(CONTACT_ID6),
      'This id should be in the match results'
    );
    Assert.areEqual(
      CONTACT_ID1,
      sourceIdToResolutionResult.get(CONTACT_ID4).masterCrmId,
      'The masterCrmId should match the expected value'
    );

    Assert.areEqual(
      CONTACT_ID3,
      sourceIdToResolutionResult.get(CONTACT_ID6).masterCrmId,
      'The masterCrmId should match the expected value'
    );
    Assert.areEqual(
      0,
      sourceIdToResolutionResult.get(CONTACT_ID4).recordErrors.size(),
      'No record-level errors are expected'
    );
    Assert.areEqual(
      0,
      sourceIdToResolutionResult.get(CONTACT_ID6).recordErrors.size(),
      'No record-level errors are expected'
    );

    //Per record asserts - results, failures
    Assert.areEqual(
      1,
      sourceIdToResolutionResult.get(CONTACT_ID9).recordErrors.size(),
      'Record-level errors are expected'
    );

    //Per record asserts - creates
    Assert.isTrue(
      emailToContact.containsKey(CONTACT_EMAIL4),
      'This email should be in the create records'
    );
    Assert.isTrue(
      emailToContact.containsKey(CONTACT_EMAIL5),
      'This email should be in the create records'
    );
    Assert.isNull(
      emailToContact.get(CONTACT_EMAIL4).Id,
      'The Id should be null to prepare for insert'
    );
    Assert.areEqual(
      CONTACT_NAME5,
      emailToContact.get(CONTACT_EMAIL4).LastName,
      'The expected last name should be set'
    );
    Assert.isNull(
      emailToContact.get(CONTACT_EMAIL5).Id,
      'The Id should be null to prepare for insert'
    );
    Assert.areEqual(
      CONTACT_NAME6,
      emailToContact.get(CONTACT_EMAIL5).LastName,
      'The expected last name should be set'
    );
  }

  @IsTest
  public static void itShouldPreprocessRecordsWithDuplicateEmails() {
    //GIVEN
    Contact con1 = new Contact(
      Id = CONTACT_ID1,
      ContactSource__c = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1
    );

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    Set<Contact> preprocessedContacts = new Set<Contact>(
      matcher.preprocessRecords(new List<Contact>{ con1, con2 })
    );
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();
    Set<Contact> duplicateRecords = new Set<Contact>(
      matcher.getDuplicateRecords()
    );

    //THEN
    Assert.areEqual(
      1,
      preprocessedContacts.size(),
      'Only 1 preprocessed contact should be returned'
    );
    Assert.isTrue(
      preprocessedContacts.contains(con1),
      'The expected contact should be returned'
    );

    Assert.areEqual(
      1,
      duplicateRecords.size(),
      '1 duplicate record should be returned'
    );
    Assert.isTrue(
      duplicateRecords.contains(con2),
      'The expected duplicate contact should be returned'
    );
  }

  @IsTest
  public static void itShouldPopulateLinkagesWithDuplicateEmails() {
    //GIVEN
    Contact con1 = (Contact) JSON.deserialize(MOCK_CONTACT_STR1, Contact.class);
    Contact con2 = (Contact) JSON.deserialize(MOCK_CONTACT_STR1, Contact.class);
    con2.LastName = CONTACT_NAME2;

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    matcher.populateLinkages(new List<Contact>{ con1, con2 });

    //THEN
    Assert.isTrue(
      matcher.emailToUid.size() == 1,
      'Expected 1 email to uid mapping'
    );
    Assert.isTrue(
      matcher.emailToMasterCrmId.size() == 1,
      'Expected 1 email to master crm id mapping'
    );
    Assert.areEqual(
      CONTACT_ID1,
      matcher.emailToMasterCrmId.get(CONTACT_EMAIL1),
      'Expected master crm id to be ' + CONTACT_ID1 + ''
    );
  }

  @IsTest
  public static void itShouldPreprocessRecordsAndPopulateEmailToSourceId() {
    //GIVEN
    Contact con1 = new Contact(
      Id = CONTACT_ID1,
      ContactSource__c = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL2
    );

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    Set<Contact> preprocessedContacts = new Set<Contact>(
      matcher.preprocessRecords(new List<Contact>{ con1, con2 })
    );
    Map<String, Id> emailToSourceId = matcher.getRecordIdentifierToSourceId();

    //THEN
    Assert.isTrue(
      emailToSourceId.containsKey(CONTACT_EMAIL1),
      'Expected email to source id to contain ' + CONTACT_EMAIL1 + ''
    );
    Assert.isTrue(
      emailToSourceId.containsKey(CONTACT_EMAIL2),
      'Expected email to source id to contain ' + CONTACT_EMAIL2 + ''
    );
    Assert.areEqual(
      CONTACT_ID1,
      emailToSourceId.get(CONTACT_EMAIL1),
      'Expected source id to be ' + CONTACT_ID1 + ''
    );
    Assert.areEqual(
      CONTACT_ID2,
      emailToSourceId.get(CONTACT_EMAIL2),
      'Expected source id to be ' + CONTACT_ID2 + ''
    );
  }

  @IsTest
  public static void itShouldGetExistingRecords() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    Account acc1 = new Account(Name = 'Test Account');
    insert acc1;
    Contact con1 = new Contact(
      AccountId = acc1.Id,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );
    Contact con2 = new Contact(
      AccountId = acc1.Id,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL2
    );
    Contact con3 = new Contact( //non-retrieved record
      AccountId = acc1.Id,
      LastName = CONTACT_NAME3,
      Email = CONTACT_EMAIL3
    );
    insert new List<Contact>{ con1, con2, con3 };
    Assert.areEqual(
      3,
      [SELECT Id FROM Contact].size(),
      '3 contacts should be created'
    );
    Set<String> emailsToSearch = new Set<String>{
      CONTACT_EMAIL1,
      CONTACT_EMAIL2
    };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    Map<Id, Contact> retrievedRecords;
    System.runAs(testUser) {
      retrievedRecords = new Map<Id, Contact>(
        matcher.getExistingRecords(emailsToSearch)
      );
    }

    //THEN
    Assert.areEqual(
      2,
      retrievedRecords.size(),
      'Expected 2 records to be retrieved'
    );
    Assert.isTrue(
      retrievedRecords.containsKey(con1.Id),
      'Expected retrieved records to contain: ' + con1.Id + ''
    );
    Assert.isTrue(
      retrievedRecords.containsKey(con2.Id),
      'Expected retrieved records to contain: ' + con2.Id + ''
    );
    Assert.isNotNull(
      retrievedRecords.get(con1.Id).SCV_UID__c,
      'Expected retrieved record to have SCV_UID__c'
    );
    Assert.isNotNull(
      retrievedRecords.get(con2.Id).SCV_UID__c,
      'Expected retrieved record to have SCV_UID__c'
    );
  }

  @IsTest
  public static void itShouldGetExistingRecordsWithCorrectOrdering() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(Name = 'Test Account');
    insert acc1;

    Contact con1 = new Contact(
      AccountId = acc1.Id,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );
    Contact con2 = new Contact(
      AccountId = acc1.Id,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL2
    );
    Contact con3 = new Contact( //non-retrieved record
      AccountId = acc1.Id,
      LastName = CONTACT_NAME3,
      Email = CONTACT_EMAIL3
    );
    Contact con4 = new Contact(
      AccountId = acc1.Id,
      LastName = CONTACT_NAME4,
      Email = CONTACT_EMAIL4
    );
    insert new List<Contact>{ con1, con2, con3, con4 };

    DateTime con1CreatedDate = DateTime.now(); //newest record
    DateTime con2CreatedDate = DateTime.now().addDays(-15); //oldest record
    DateTime con3CreatedDate = DateTime.now().addDays(-10);
    DateTime con4CreatedDate = DateTime.now().addDays(-5);

    Test.setCreatedDate(con1.Id, con1CreatedDate);
    Test.setCreatedDate(con2.Id, con2CreatedDate);
    Test.setCreatedDate(con3.Id, con3CreatedDate);
    Test.setCreatedDate(con4.Id, con4CreatedDate);

    Assert.areEqual(
      4,
      [SELECT Id FROM Contact].size(),
      '4 contacts should be created'
    );
    Set<String> emailsToSearch = new Set<String>{
      CONTACT_EMAIL1,
      CONTACT_EMAIL2,
      CONTACT_EMAIL4
    };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher();
    Map<Id, Contact> retrievedRecords;
    System.runAs(testUser) {
      retrievedRecords = new Map<Id, Contact>(
        matcher.getExistingRecords(emailsToSearch)
      );
    }

    //THEN
    Assert.areEqual(
      3,
      retrievedRecords.size(),
      'Expected 3 records to be retrieved'
    );
    List<Contact> retrievedRecordsList = retrievedRecords.values();
    Assert.areEqual(
      con2.Id,
      retrievedRecordsList[0].Id,
      'Oldest record - expected first retrieved record to be: ' + con2.Id + ''
    );
    Assert.areEqual(
      con4.Id,
      retrievedRecordsList[1].Id,
      'Mid record - expected second retrieved record to be: ' + con4.Id + ''
    );
    Assert.areEqual(
      con1.Id,
      retrievedRecordsList[2].Id,
      'Newest record - expected final retrieved record to be: ' + con1.Id + ''
    );
  }

  @IsTest
  public static void itShouldMatchToRecordsCaseInsensitive() {
    //GIVEN
    ///target record
    Contact con1 = (Contact) JSON.deserialize(MOCK_CONTACT_STR1, Contact.class);
    con1.Id = CONTACT_ID1;
    con1.LastName = CONTACT_NAME1;
    con1.Email = CONTACT_EMAIL1;
    con1.Email = CONTACT_EMAIL1;

    ///source record - should match to target record
    Account acc1 = (Account) JSON.deserialize(MOCK_ACCOUNT_STR, Account.class);
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      Account = acc1,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1.toUpperCase(),
      Email__c = CONTACT_EMAIL1.toUpperCase()
    );

    //WHEN
    ScvContactMatcher matcher = getContactMatcher(
      new Map<String, String>{ CONTACT_ID2 => acc1.SCV_UID__c }
    );
    matcher.setExistingRecords(new List<Contact>{ con1 });
    matcher.parentAccounts = new List<Account>{ acc1 };
    matcher.processRecords(new List<Contact>{ con2 });
    List<Contact> recordsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();

    //THEN
    Assert.areEqual(
      0,
      recordsToCreate.size(),
      'Expected 0 records to be created'
    );
    Assert.areEqual(1, results.size(), 'Expected 1 resolution result');
    Assert.areEqual(
      CONTACT_ID2,
      results[0].Id,
      'Expected source record id to be ' + CONTACT_ID2 + ''
    );

    Assert.areEqual(
      0,
      results[0].recordErrors.size(),
      'Expected 0 record errors'
    );
    Assert.areEqual(
      CONTACT_ID1,
      results[0].masterCrmId,
      'Expected mastercrm record id to be ' + CONTACT_ID1 + ''
    );
    Assert.areEqual(
      CONTACT_UID1,
      results[0].resolvedRecordUid,
      'Expected resolved record uid to be ' + CONTACT_UID1 + ''
    );
  }

  @SuppressWarnings('PMD.NcssCount') //Justification: test method
  @IsTest
  public static void itShouldProcessDuplicateRecords() {
    //GIVEN
    ///existing record
    Contact con1 = (Contact) JSON.deserialize(MOCK_CONTACT_STR1, Contact.class);
    con1.Id = CONTACT_ID1;
    con1.LastName = CONTACT_NAME1;
    con1.Email = CONTACT_EMAIL1;
    con1.Email = CONTACT_EMAIL1;

    ///service records - should match to target record
    Account acc1 = (Account) JSON.deserialize(MOCK_ACCOUNT_STR, Account.class);
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      Account = acc1,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1.toUpperCase(),
      Email__c = CONTACT_EMAIL1.toUpperCase()
    ); //2., 4. match to existing record => C. resolution result
    Contact con3 = new Contact(
      Id = CONTACT_ID3,
      ContactSource__c = CONTACT_ID3,
      Account = acc1,
      LastName = CONTACT_NAME3,
      Email = CONTACT_EMAIL1.toUpperCase(),
      Email__c = CONTACT_EMAIL1.toUpperCase()
    ); //4. dupe on email, match to existing record => C. resolution result

    Contact con4 = new Contact(
      Id = CONTACT_ID4,
      ContactSource__c = CONTACT_ID4,
      Account = acc1,
      LastName = CONTACT_NAME4,
      Email = CONTACT_EMAIL2,
      Email__c = CONTACT_EMAIL2
    ); //1. no match, create => A. create record
    Contact con5 = new Contact(
      Id = CONTACT_ID5,
      ContactSource__c = CONTACT_ID5,
      Account = acc1,
      LastName = CONTACT_NAME5,
      Email = CONTACT_EMAIL2,
      Email__c = CONTACT_EMAIL2
    ); //3. no match, create dupe => B. duplicate

    Map<Id, String> serviceRecordIdToUid = new Map<Id, String>{
      CONTACT_ID2 => con1.SCV_UID__c,
      CONTACT_ID3 => con1.SCV_UID__c
    };
    Map<Id, String> serviceRecordIdToMasterCrmId = new Map<Id, String>{
      CONTACT_ID2 => con1.Id,
      CONTACT_ID3 => con1.Id
    };

    Set<String> expectedCreateRecordsEmails = new Set<String>{ CONTACT_EMAIL2 };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher(
      new Map<String, String>{
        CONTACT_ID2 => acc1.SCV_UID__c,
        CONTACT_ID3 => acc1.SCV_UID__c,
        CONTACT_ID4 => acc1.SCV_UID__c,
        CONTACT_ID5 => acc1.SCV_UID__c
      }
    );
    matcher.setExistingRecords(new List<Contact>{ con1 });
    matcher.parentAccounts = new List<Account>{ acc1 };
    matcher.processRecords(new List<Contact>{ con2, con3, con4, con5 });
    List<Contact> recordsToCreate = matcher.getRecordsToCreate();
    List<ScvResolutionResult> results = matcher.getChildIdToResolutionResults()
      .values();

    //THEN
    //process results
    Set<String> actualCreateRecordsEmails = new Set<String>();
    for (Contact c : recordsToCreate) {
      actualCreateRecordsEmails.add(c.Email);
    }
    Set<Id> resultServiceRecordIds = new Set<Id>();
    for (ScvResolutionResult result : results) {
      resultServiceRecordIds.add(result.Id);
    }
    //
    //Asserts
    ///A. record creations - con4
    Assert.areEqual(
      1,
      recordsToCreate.size(),
      'Expected 1 records to be created'
    );
    Assert.isTrue(
      expectedCreateRecordsEmails.equals(actualCreateRecordsEmails),
      'Expected and actual create records emails should be equal'
    );
    Assert.isNull(
      recordsToCreate[0].Id,
      'Records to create must have a null Id to insert'
    );
    ///B. duplicate create records - con5
    //// cannot be matched to a UID inside the matcher as record they are a dupe of is yet to be inserted to the db
    List<Contact> detectedDuplicateRecords = matcher.getDuplicateRecords();
    Assert.areEqual(
      1,
      detectedDuplicateRecords.size(),
      'Expected 1 duplicate contact'
    );
    Assert.areEqual(
      con5.Id,
      detectedDuplicateRecords[0].Id,
      'Expected duplicate record id to be ' + con5.Id
    );

    ///C. resolution results - con2, con3
    Assert.areEqual(2, results.size(), 'Expected 2 results');
    System.debug('***: ' + results);
    Assert.isTrue(
      resultServiceRecordIds.contains(CONTACT_ID2),
      'Expected result to contain ' + CONTACT_ID2 + ''
    );
    Assert.isTrue(
      resultServiceRecordIds.contains(CONTACT_ID3),
      'Expected result to contain ' + CONTACT_ID3 + ''
    );
    for (ScvResolutionResult res : results) {
      Assert.areEqual(
        serviceRecordIdToUid.get(res.Id),
        res.resolvedRecordUid,
        'Expected resolvedRecordUid to match'
      );
      Assert.areEqual(
        serviceRecordIdToMasterCrmId.get(res.Id),
        res.masterCrmId,
        'Expected masterCrmId to match'
      );
      Assert.areEqual(0, res.recordErrors.size(), 'Expected no record errors');
    }
  }

  @IsTest
  public static void itShouldGetSObjectType() {
    Assert.areEqual(
      Contact.SObjectType,
      getContactMatcher().getSObjectType(),
      'Expected SObjectType to be Contact'
    );
  }

  @IsTest
  public static void itShouldGetRecordIdentifierToSourceId() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = (Account) JSON.deserialize(MOCK_ACCOUNT_STR, Account.class);
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      Account = acc1,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1.toUpperCase(),
      Email__c = CONTACT_EMAIL1.toUpperCase()
    );

    //WHEN
    ScvContactMatcher matcher;
    Map<String, Id> recordIdentifierToSourceId;
    System.runAs(testUser) {
      matcher = getContactMatcher(
        new Map<String, String>{ CONTACT_ID2 => acc1.SCV_UID__c }
      );
      matcher.parentAccounts = new List<Account>{ acc1 };
      matcher.processRecords(new List<Contact>{ con2 });
      recordIdentifierToSourceId = matcher.getRecordIdentifierToSourceId();
    }

    //THEN
    Assert.isTrue(
      recordIdentifierToSourceId.containsKey(CONTACT_EMAIL1),
      'Expected recordIdentifierToSourceId to contain ' + CONTACT_EMAIL1 + ''
    );
    Assert.areEqual(
      CONTACT_ID2,
      recordIdentifierToSourceId.get(CONTACT_EMAIL1),
      'Expected recordIdentifierToSourceId to be ' + CONTACT_ID2 + ''
    );
  }

  @IsTest
  public static void itShouldHandleDuplicatesWithParentAccountResolutionFailures() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = (Account) JSON.deserialize(MOCK_ACCOUNT_STR, Account.class);
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      Account = acc1,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1.toUpperCase(),
      Email__c = CONTACT_EMAIL1.toUpperCase()
    );

    //WHEN
    List<ScvResolutionResult> results;
    System.runAs(testUser) {
      ScvContactMatcher matcher = getContactMatcher(
        new Map<String, String>{ CONTACT_ID2 => acc1.SCV_UID__c }
      );
      matcher.processRecords(new List<Contact>{ con2 });
      results = matcher.getChildIdToResolutionResults().values();
    }

    //THEN
    Assert.areEqual(1, results.size(), 'Expected 1 resolution results');
  }

  @IsTest
  public static void itShouldHandleDuplicatesNotResolvingToParentAccounts() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();

    Contact con1 = new Contact(
      Id = CONTACT_ID1,
      ContactSource__c = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );
    Contact con2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1
    );

    Map<String, String> sourceRecordIdToParentUid = new Map<String, String>();

    //WHEN
    ScvContactMatcher matcher;
    List<ScvResolutionResult> resResults;
    System.runAs(testUser) {
      matcher = getContactMatcher(sourceRecordIdToParentUid);
      matcher.processRecords(new List<Contact>{ con1, con2 });
      //simulate re-run for duplicate
      List<SObject> duplicateRecords = matcher.getDuplicateRecords();
      Assert.areEqual(
        1,
        duplicateRecords.size(),
        '1 duplicate record is expected'
      );
      List<SObject> createdRecords = matcher.getRecordsToCreate();
      Assert.areEqual(
        0,
        createdRecords.size(),
        '0 records to create are expected'
      );
      matcher.setExistingRecords(createdRecords);
      matcher.processRecords(duplicateRecords);
      resResults = matcher.getChildIdToResolutionResults().values();
    }

    //THEN
    ScvResolutionResult result1;
    ScvResolutionResult result2;
    for (ScvResolutionResult res : resResults) {
      if (res.Id == CONTACT_ID1) {
        result1 = res;
      } else if (res.Id == CONTACT_ID2) {
        result2 = res;
      }
    }
    Assert.areEqual(2, resResults.size(), '2 results are expected');
    Assert.isNotNull(result1, 'Result 1 should be set');
    Assert.isNotNull(result2, 'Result 2 should be set');

    Assert.areEqual('', result1.masterCrmId, '');
    Assert.areEqual('', result1.resolvedRecordUid, '');
    Assert.areEqual(1, result1.recordErrors.size(), '');
    Assert.areEqual(
      'NO_CON_PARENT',
      result1.recordErrors[0].errorStatusCode,
      ''
    );
    Assert.areEqual('', result2.masterCrmId, '');
    Assert.areEqual('', result2.resolvedRecordUid, '');
    Assert.areEqual(1, result2.recordErrors.size(), '');
    Assert.areEqual(
      'NO_CON_PARENT',
      result2.recordErrors[0].errorStatusCode,
      ''
    );
  }

  @IsTest
  public static void itShouldCreateContactsThatCanBeInsertedIntegration() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    ///a db Account
    Account parentAccount = new Account(Name = ACC_NAME1);
    insert parentAccount;
    List<Contact> contactsToCreate;
    System.runAs(testUser) {
      parentAccount = [
        SELECT Id, SCV_UID__c
        FROM Account
        WHERE Id = :parentAccount.Id
      ];

      /// a service contact that doesn't match to db
      Contact con1 = new Contact(
        Id = CONTACT_ID1,
        ContactSource__c = CONTACT_ID1,
        LastName = CONTACT_NAME1,
        Email = CONTACT_EMAIL1,
        Email__c = CONTACT_EMAIL1
      );

      Map<String, String> sourceRecordIdToParentUid = new Map<String, String>{
        CONTACT_ID1 => parentAccount.SCV_UID__c
      };

      //WHEN
      ScvContactMatcher matcher = getContactMatcher(sourceRecordIdToParentUid);
      matcher.processRecords(new List<Contact>{ con1 });
      List<ScvResolutionResult> resolutionResults = matcher.getChildIdToResolutionResults()
        .values();
      Assert.areEqual(
        0,
        resolutionResults.size(),
        'No resolution results are expected'
      );
      contactsToCreate = matcher.getRecordsToCreate();
      Assert.areEqual(
        1,
        contactsToCreate.size(),
        '1 contact to create is expected'
      );
    }
    Exception actualException;
    try {
      insert contactsToCreate;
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

  /**
   * SCV-258 - Person Account Matching Issue - Contact creation under Person Accounts
   */
  @IsTest
  public static void itShouldCorrectlyMatchContactsWithPersonAccountParents() {
    //GIVEN - a person account
    List<RecordType> recordType = [
      SELECT Id
      FROM RecordType
      WHERE Name = 'Person Account'
      LIMIT 1
    ];
    Account personAccount = new Account(
      LastName = ACC_NAME1,
      RecordTypeId = recordType[0].Id
    );
    insert personAccount;
    personAccount = [
      SELECT Id, SCV_UID__c, SCV_UID__pc, IsPersonAccount, PersonContactId
      FROM Account
      WHERE Id = :personAccount.Id
    ];
    Assert.isTrue(
      personAccount.IsPersonAccount,
      'This record should be a person account'
    );
    //Prepare a Contact for matching
    Contact sourceContact = new Contact(
      Id = CONTACT_ID1,
      ContactSource__c = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );

    Map<String, String> sourceRecordIdToParentUid = new Map<String, String>{
      CONTACT_ID1 => personAccount.SCV_UID__c
    };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher(sourceRecordIdToParentUid);
    matcher.processRecords(new List<Contact>{ sourceContact });

    //THEN

    Assert.areEqual(
      0,
      matcher.getRecordsToCreate().size(),
      'Failing to match to a db Contact, as the Parent Account is a Person Account, the Person Account\'s IUKP UID should be returned and no records set for creation'
    );
    Assert.areEqual(
      1,
      matcher.getChildIdToResolutionResults().size(),
      'A resolution result should be produced in this scenario'
    );
    Assert.isTrue(
      matcher.getChildIdToResolutionResults().containsKey(CONTACT_ID1),
      'The expected resolution result should be produced in this scenario'
    );
    ScvResolutionResult result = matcher.getChildIdToResolutionResults()
      .get(CONTACT_ID1);
    Assert.areEqual(
      CONTACT_ID1,
      result.Id,
      'The correct Id should be returned'
    );
    Assert.areEqual(
      personAccount.SCV_UID__pc,
      result.resolvedRecordUid,
      'The correct UID should be returned'
    );
    Assert.areEqual(
      personAccount.PersonContactId,
      result.masterCrmId,
      'The Person Account Contact element Id should be returned'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'No errors should be returned'
    );
  }

  /**
   * SCV-258 - Person Account Matching Issue - Contact creation under Person Accounts
   */
  @IsTest
  public static void itShouldCorrectlyMatchContactsWithPersonAccountParentsWithDuplicates() {
    //GIVEN - a person account
    List<RecordType> recordType = [
      SELECT Id
      FROM RecordType
      WHERE Name = 'Person Account'
      LIMIT 1
    ];
    Account personAccount = new Account(
      LastName = ACC_NAME1,
      RecordTypeId = recordType[0].Id
    );
    insert personAccount;
    personAccount = [
      SELECT Id, SCV_UID__c, SCV_UID__pc, IsPersonAccount, PersonContactId
      FROM Account
      WHERE Id = :personAccount.Id
    ];
    Assert.isTrue(
      personAccount.IsPersonAccount,
      'This record should be a person account'
    );
    //Prepare a Contact for matching
    Contact sourceContact = new Contact(
      Id = CONTACT_ID1,
      ContactSource__c = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );

    Contact sourceContact2 = new Contact(
      Id = CONTACT_ID2,
      ContactSource__c = CONTACT_ID2,
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL1
    );

    Map<String, String> sourceRecordIdToParentUid = new Map<String, String>{
      CONTACT_ID1 => personAccount.SCV_UID__c,
      CONTACT_ID2 => personAccount.SCV_UID__c
    };

    //WHEN
    ScvContactMatcher matcher = getContactMatcher(sourceRecordIdToParentUid);
    matcher.processRecords(new List<Contact>{ sourceContact, sourceContact2 });

    //THEN

    Assert.areEqual(
      0,
      matcher.getRecordsToCreate().size(),
      'Failing to match to a db Contact, as the Parent Account is a Person Account, the Person Account\'s IUKP UID should be returned and no records set for creation'
    );
    Assert.areEqual(
      2,
      matcher.getChildIdToResolutionResults().size(),
      'A resolution result should be produced in this scenario'
    );
    //Record 1
    Assert.isTrue(
      matcher.getChildIdToResolutionResults().containsKey(CONTACT_ID1),
      'The expected resolution result should be produced in this scenario'
    );
    ScvResolutionResult result = matcher.getChildIdToResolutionResults()
      .get(CONTACT_ID1);
    Assert.areEqual(
      CONTACT_ID1,
      result.Id,
      'The correct Id should be returned'
    );
    Assert.areEqual(
      personAccount.SCV_UID__pc,
      result.resolvedRecordUid,
      'The correct UID should be returned'
    );
    Assert.areEqual(
      personAccount.PersonContactId,
      result.masterCrmId,
      'The Person Account Contact element Id should be returned'
    );
    Assert.areEqual(
      0,
      result.recordErrors.size(),
      'No errors should be returned'
    );
    //Record 2
    Assert.isTrue(
      matcher.getChildIdToResolutionResults().containsKey(CONTACT_ID2),
      'The expected resolution result should be produced in this scenario'
    );
    ScvResolutionResult result2 = matcher.getChildIdToResolutionResults()
      .get(CONTACT_ID2);
    Assert.areEqual(
      CONTACT_ID2,
      result2.Id,
      'The correct Id should be returned'
    );
    Assert.areEqual(
      personAccount.SCV_UID__pc,
      result2.resolvedRecordUid,
      'The correct UID should be returned'
    );
    Assert.areEqual(
      personAccount.PersonContactId,
      result2.masterCrmId,
      'The Person Account Contact element Id should be returned'
    );
    Assert.areEqual(
      0,
      result2.recordErrors.size(),
      'No errors should be returned'
    );
  }

  //UTILS
  private static ScvContactMatcher getContactMatcher() {
    return new ScvContactMatcher(new Map<String, String>(), ScvSourceSystem.BG);
  }

  private static ScvContactMatcher getContactMatcher(
    Map<String, String> sourceRecordIdToParentUid
  ) {
    return new ScvContactMatcher(sourceRecordIdToParentUid, ScvSourceSystem.BG);
  }

  private static Contact getMockContact(
    String accountId,
    String scvUid,
    String accScvUid
  ) {
    String mockContact =
      '{"attributes":{"type":"Contact","url":"/services/data/v66.0/sobjects/Contact/003Pt00000Wr57HIAR"},"SCV_UID__c":"' +
      scvUid +
      '","AccountId":"' +
      accountId +
      '","Account":{"attributes":{"type":"Account","url":"/services/data/v66.0/sobjects/Account/001Pt00000XDuYyIAL"},"Id":"' +
      accountId +
      '","SCV_UID__c":"' +
      accScvUid +
      '"}}';
    Contact con = (Contact) JSON.deserialize(mockContact, Contact.class);
    return con;
  }
}
