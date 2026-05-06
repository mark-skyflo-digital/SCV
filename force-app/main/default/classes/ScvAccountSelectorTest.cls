@IsTest
public with sharing class ScvAccountSelectorTest {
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
  private static final string UID1 = 'IUKO-000014';

  @IsTest
  public static void itShouldGetCreatedAccounts() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc1 = new Account(Name = ACC_NAME1);
    Account acc2 = new Account(Name = ACC_NAME2);
    Account acc3 = new Account(Name = ACC_NAME3);

    insert new List<Account>{ acc1, acc2, acc3 };

    //WHEN
    Set<Id> createdRecordIds;
    List<Account> accounts;
    System.runAs(testUser) {
      ScvAccountSelector selector = getSelector();
      createdRecordIds = new Set<Id>{ acc2.Id };
      accounts = getSelector().getCreatedRecords(createdRecordIds);
    }

    //THEN
    Assert.areEqual(1, accounts.size(), 'Only 1 account should be returned');
    Assert.areEqual(acc2.Id, accounts[0].Id, 'Account 2 should be returned');
  }

  @IsTest
  public static void itShouldGetCreatedAccountsStandardUser() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithNoPerms();
    Account acc1 = new Account(Name = ACC_NAME1);
    Account acc2 = new Account(Name = ACC_NAME2);
    Account acc3 = new Account(Name = ACC_NAME3);

    insert new List<Account>{ acc1, acc2, acc3 };

    //WHEN
    Exception receivedException;
    Set<Id> createdRecordIds;
    List<Account> accounts;
    try {
      System.runAs(testUser) {
        ScvAccountSelector selector = getSelector();
        createdRecordIds = new Set<Id>{ acc2.Id };
        accounts = getSelector().getCreatedRecords(createdRecordIds);
      }
    } catch (Exception e) {
      receivedException = e;
    }

    //THEN
    Assert.isNotNull(
      receivedException,
      'An access exception is expected for standard users with no SCV perms'
    );
  }

  @IsTest
  public static void itShouldGetSObjectType() {
    Assert.areEqual(
      Account.SObjectType,
      getSelector().getSObjectType(),
      'Account should be returned'
    );
  }

  private static ScvAccountSelector getSelector() {
    return new ScvAccountSelector();
  }
}
