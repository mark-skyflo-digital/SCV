@IsTest
public with sharing class ScvAccountMatcherTest {
  private static final String ACC_NAME1 = 'Account1';
  private static final String ACC_NAME2 = 'Account2';
  private static final String ACC_NAME3 = 'Account3';
  private static final String ACC_NAME4 = 'Account4';
  private static final String ACC_NAME5 = 'Account5';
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

  @IsTest
  public static void itShouldRetrieveSuppliedExistingAccounts() {
    //GIVEN - a list of mock accounts
    List<Account> accs = new List<Account>{
      new Account(Id = ACC_ID1, Name = 'Valid Account1'),
      new Account(Id = ACC_ID2, Name = 'Valid Account2')
    };

    //WHEN - getExistingAccounts is called
    ScvAccountMatcher matcher = getAccountMatcher();
    matcher.existingAccounts = accs;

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

  @SuppressWarnings('PMD.MethodNamingConventions') // false positive
  @IsTest
  public static void itShouldStripDupeValue_duplicateName() {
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

  @SuppressWarnings('PMD.MethodNamingConventions') // false positive
  @IsTest
  public static void itShouldStripDupeValue_duplicateAccountNumber() {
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

  @SuppressWarnings('PMD.MethodNamingConventions') // false positive
  @IsTest
  public static void itShouldPopulateLinkages_duplicateNameAndAccountNumber() {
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
    //dupe account (account number)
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
      matcher.accountNameToUid.containsKey(ACC_NAME1),
      'Account 1 should be in the map'
    );
    Assert.isTrue(
      matcher.accountNameToMasterCrmId.containsKey(ACC_NAME1),
      'Account 1 should be in the map'
    );
    Assert.areEqual(
      ACC_ID1,
      matcher.accountNameToMasterCrmId.get(ACC_NAME1),
      'Account 1 should be in the map'
    );
    //ACC2
    Assert.isTrue(
      matcher.accountNameToUid.containsKey(ACC_NAME2),
      'Account 2 should be in the map'
    );
    Assert.areEqual(
      ACC_ID2,
      matcher.accountNameToMasterCrmId.get(ACC_NAME2),
      'Account 2 should be in the map'
    );
    //ACC3 - dupe Name
    Assert.isFalse(
      matcher.accountNameToUid.containsKey(ACC_NAME3),
      'Account 3 should not be in the map'
    );
    //ACC4
    Assert.isTrue(
      matcher.accountNameToUid.containsKey(ACC_NAME4),
      'Account 4 should be in the map'
    );
    Assert.isTrue(
      matcher.companyNumberToUid.containsKey(ACC_NUM1),
      'Account 4 should be in the map'
    );
    Assert.areEqual(
      ACC_ID4,
      matcher.accountNameToMasterCrmId.get(ACC_NAME4),
      'Account 4 should be in the map'
    );
    //ACC5 - dupe AccountNumber
    Assert.isFalse(matcher.accountNameToUid.containsKey(ACC_NAME5), '');
  }

  //UTILS
  private static ScvAccountMatcher getAccountMatcher() {
    return new ScvAccountMatcher();
  }
}
