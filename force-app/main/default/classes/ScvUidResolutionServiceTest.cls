@isTest
public class ScvUidResolutionServiceTest {
  private static final Id acc1Id = '0018b000020UT9KAAW';
  private static final Id acc2Id = '0018b000020UT8KAAW';
  private static final Id acc4Id = '0018b000020UT7KAAW';
  private static final Id acc5Id = '0018b000020UT6KAAW';
  private static final Id acc6Id = '0018b000020UT5KAAW';
  private static final String acc1Name = 'Account1';
  private static final String acc2Name = 'Account2';
  private static final String acc4Name = 'Account4';
  private static final String acc6Name = 'Account6';

  @isTest
  public static void itShouldGetValidAccount() {
    //GIVEN - a valid account
    List<Account> accs = new List<Account>{
      new Account(Id = acc1Id, Name = 'Valid Account'),
      new Account(Id = acc2Id),
      new Account()
    };

    //WHEN - getValidAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    List<Account> validAccs = surs.getValidAccounts(accs);

    //THEN - the valid account should be returned
    Assert.areEqual(1, validAccs.size());
    Assert.areEqual(acc1Id, validAccs[0].Id);
  }

  @isTest
  public static void itShouldStripInvalidAccount_nullId() {
    //GIVEN - an invalid account
    Id acc1Id;
    List<Account> accs = new List<Account>{
      new Account(Id = acc1Id, Name = 'Invalid Account')
    };

    //WHEN - getValidAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    List<Account> validAccs = surs.getValidAccounts(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(0, validAccs.size());
  }

  @isTest
  public static void itShouldStripInvalidAccount_noName() {
    //GIVEN - an invalid account
    List<Account> accs = new List<Account>{ new Account(Id = acc1Id) };

    //WHEN - getValidAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    List<Account> validAccs = surs.getValidAccounts(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(0, validAccs.size());
  }

  @isTest
  public static void itShouldStripInvalidAccount_duplicateName() {
    //GIVEN - an ivalid account
    List<Account> accs = new List<Account>{
      new Account(Id = acc1Id, Name = 'Valid Account'),
      new Account(Id = acc2Id, Name = 'Valid Account')
    };

    //WHEN - getValidAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    List<Account> validAccs = surs.getValidAccounts(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(1, validAccs.size());
    Assert.areEqual(acc1Id, validAccs[0].Id);
  }

  @isTest
  public static void itShouldRetrieveSuppliedExistingAccounts() {
    //GIVEN - a list of mock accounts
    List<Account> accs = new List<Account>{
      new Account(Id = acc1Id, Name = 'Valid Account1'),
      new Account(Id = acc2Id, Name = 'Valid Account2')
    };

    //WHEN - getExistingAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    surs.existingAccounts = accs;

    //THEN - the mocked accounts are returned
    List<Account> existingAccounts = surs.getExistingAccounts(
      new Set<String>()
    );
    Assert.areEqual(2, existingAccounts.size());
    Assert.areEqual(acc1Id, existingAccounts[0].Id);
    Assert.areEqual(acc2Id, existingAccounts[1].Id);
  }

  @isTest
  public static void itShouldRetrieveSuppliedCreatedAccounts() {
    //GIVEN - a list of mock accounts
    List<Account> accs = new List<Account>{
      new Account(Id = acc1Id, Name = 'Valid Account1'),
      new Account(Id = acc2Id, Name = 'Valid Account2')
    };

    //WHEN - getExistingAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    surs.createdAccounts = accs;

    //THEN - the mocked accounts are returned
    List<Account> createdAccounts = surs.getCreatedAccounts(new Set<Id>());
    Assert.areEqual(2, createdAccounts.size());
    Assert.areEqual(acc1Id, createdAccounts[0].Id);
    Assert.areEqual(acc2Id, createdAccounts[1].Id);
  }

  @isTest
  public static void itShouldRetrieveSuppliedSaveResult() {
    //GIVEN - a list of mock accounts
    List<Database.SaveResult> expectedSr = new List<Database.SaveResult>{
      (Database.SaveResult) JSON.deserialize(
        '{"success":true,"id":"' + acc1Id + '"}',
        Database.SaveResult.class
      )
    };

    //WHEN - getExistingAccounts is called
    ScvUidResolutionService surs = new ScvUidResolutionService();
    surs.saveResult = expectedSr;

    //THEN - the mocked accounts are returned
    List<Database.SaveResult> receivedSr = surs.getSaveResults(
      new List<Account>()
    );
    Assert.areEqual(1, receivedSr.size());
    Assert.areEqual(acc1Id, receivedSr[0].getId());
  }

  @IsTest
  public static void itShouldParseStandardDatabaseErrors() {
    //GIVEN
    List<Account> accs = new List<Account>{
      new Account(Name = acc1Name),
      new Account(), //Missing required field 'Name'
      new Account(Name = acc2Name)
    };
    List<Database.SaveResult> saveRes = Database.insert(accs, false);

    //Also validates the save results are in the same order as the corresponding list of inserted accounts
    Assert.areEqual(0, saveRes[0].getErrors().size());
    Assert.areNotEqual(0, saveRes[1].getErrors().size());
    Assert.areEqual(0, saveRes[2].getErrors().size());
    List<Database.Error> saveErrors = saveRes[1].getErrors();

    //WHEN
    ScvUidResolutionService surs = new ScvUidResolutionService();
    List<ScvRecordError> recordErrors = surs.parseErrors(saveErrors);

    //THEN
    Assert.areEqual(1, recordErrors.size());
    Assert.areEqual(
      'Required fields are missing: [Name]',
      recordErrors[0].errorMessage
    );
    Assert.areEqual('REQUIRED_FIELD_MISSING', recordErrors[0].errorStatusCode);
    Assert.areEqual(1, recordErrors[0].errorFields.size());
    Assert.areEqual('Name', recordErrors[0].errorFields[0]);
  }

  @IsTest
  public static void itShouldGetResolvedAccountUids_integration() {
    //GIVEN
    //Create some accounts in the database
    Account acc1 = new Account(Name = acc1Name);
    Account acc2 = new Account(Name = acc2Name);
    List<Account> accs = new List<Account>{ acc1, acc2 };
    insert accs;
    accs = [SELECT Id, Name, SCV_UID__c FROM Account];
    Assert.areEqual(2, accs.size());
    Map<String, String> nameToUids = new Map<String, String>();
    for (Account a : accs) {
      nameToUids.put(a.Name, a.SCV_UID__c);
    }
    Account acc3 = new Account(Name = acc2Name); //add an account with a duplicate name
    insert acc3;

    //Exercise the service with accounts with same names
    Account acc1b = new Account(Name = acc1Name, Id = acc1Id);
    Account acc2b = new Account(Name = acc2Name, Id = acc2Id);
    //Add an account this will not match (which will result in a new account being created)
    Account acc4 = new Account(Name = acc4Name, Id = acc4Id);
    //Add an account without a name (which results in an exception for that record)
    Account acc5 = new Account(Id = acc5Id);

    List<Account> sourceAccs = new List<Account>{ acc1b, acc2b, acc4, acc5 };

    Map<String, Id> nameToSourceId = new Map<String, Id>{
      acc1Name => acc1Id,
      acc2Name => acc2Id
    };
    Map<Id, String> sourceIdToName = new Map<Id, String>{
      acc1Id => acc1Name,
      acc2Id => acc2Name
    };

    //WHEN
    ScvUidResolutionService surs = new ScvUidResolutionService();
    List<ScvUidResolutionService.ResolutionResult> results = surs.getResolvedAccountUids(
      sourceAccs
    );

    //THEN
    Assert.areEqual(
      sourceAccs.size(),
      results.size(),
      'Each source account passed should produce a result'
    );
    Set<Id> resultSourceIds = new Set<Id>();
    for (ScvUidResolutionService.ResolutionResult res : results) {
      resultSourceIds.add(res.Id);
      if (res.Id == acc4Id) {
        Assert.isNotNull(
          res.resolvedRecordUid,
          'This UID should have been generated by a new account being inserted'
        );
        Assert.areEqual(
          0,
          res.recordErrors.size(),
          'This record should have no exceptions'
        );
      } else if (res.Id == acc5Id) {
        Assert.areEqual(
          '',
          res.resolvedRecordUid,
          'This record should have no resolved UID'
        );
        Assert.areEqual(
          ScvUidResolutionService.NO_ACC_NAME_ERR,
          res.recordErrors[0].errorMessage,
          'This record should have the expected exception recorded'
        );
      } else {
        String resName = sourceIdToName.get(res.Id);
        String expectedUid = nameToUids.get(resName);
        Assert.areEqual(
          expectedUid,
          res.resolvedRecordUid,
          'This UID should have matched to an account in the test db'
        );
        Assert.areEqual(
          0,
          res.recordErrors.size(),
          'This record should have no exceptions'
        );
      }
    }
    Assert.isTrue(
      resultSourceIds.contains(acc1Id) &&
        resultSourceIds.contains(acc2Id) &&
        resultSourceIds.contains(acc4Id) &&
        resultSourceIds.contains(acc5Id)
    );
  }
}
