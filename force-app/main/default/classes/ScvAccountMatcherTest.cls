@IsTest
public with sharing class ScvAccountMatcherTest {
  @SuppressWarnings('PMD.AvoidHardcodingId')
  private static final String ACC_NAME1 = 'Account1';
  private static final String ACC_NAME2 = 'Account2';
  private static final String ACC_NAME3 = 'Account3';
  private static final String ACC_NAME4 = 'Account4';
  private static final String ACC_NAME5 = 'Account5';
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';
  private static final Id ACC_ID3 = '001Pt00000ZDuYyIAL';
  private static final Id ACC_ID4 = '001Pt00000CDuYyIAL';
  private static final Id ACC_ID5 = '001Pt00000DDuYyIAL';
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
    Assert.areEqual(2, existingAccounts.size());
    Assert.areEqual(ACC_ID1, existingAccounts[0].Id);
    Assert.areEqual(ACC_ID2, existingAccounts[1].Id);
  }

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
    Assert.areEqual(1, validAccs.size());
    Assert.areEqual(ACC_ID1, validAccs[0].Id);
  }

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
    Assert.areEqual(1, validAccs.size());
    Assert.areEqual(ACC_ID1, validAccs[0].Id);
  }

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
    Assert.isTrue(matcher.accountNameToUid.containsKey(ACC_NAME1));
    Assert.areEqual(ACC_ID1, matcher.accountNameToMasterCrmId.get(ACC_NAME1));
    //ACC2
    Assert.isTrue(matcher.accountNameToUid.containsKey(ACC_NAME2));
    Assert.areEqual(ACC_ID2, matcher.accountNameToMasterCrmId.get(ACC_NAME2));
    //ACC3 - dupe Name
    Assert.isFalse(matcher.accountNameToUid.containsKey(ACC_NAME3));
    //ACC4
    Assert.isTrue(matcher.accountNameToUid.containsKey(ACC_NAME4));
    Assert.isTrue(matcher.companyNumberToUid.containsKey(ACC_NUM1));
    Assert.areEqual(ACC_ID4, matcher.accountNameToMasterCrmId.get(ACC_NAME4));
    //ACC5 - dupe AccountNumber
    Assert.isFalse(matcher.accountNameToUid.containsKey(ACC_NAME5));
  }

  //UTILS
  private static ScvAccountMatcher getAccountMatcher() {
    return new ScvAccountMatcher();
  }
}
