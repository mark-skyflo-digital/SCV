@IsTest
public with sharing class ScvAccountValidatorTest {
  @SuppressWarnings('PMD.AvoidHardcodingId')
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId')
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';

  @IsTest
  public static void itShouldGetValidAccount() {
    //GIVEN - a valid account
    List<Account> accs = new List<Account>{
      new Account(Id = ACC_ID1, Name = 'Valid Account'),
      new Account(Id = ACC_ID2),
      new Account()
    };

    //WHEN - getValidAccounts is called
    ScvAccountValidator validator = new ScvAccountValidator();
    List<Account> validAccs = validator.getValidRecords(accs);

    //THEN - the valid account should be returned
    Assert.areEqual(1, validAccs.size());
    Assert.areEqual(ACC_ID1, validAccs[0].Id);
  }

  @IsTest
  public static void itShouldStripInvalidAccount_nullId() {
    //GIVEN - an invalid account
    Id ACC_ID1;
    List<Account> accs = new List<Account>{
      new Account(Id = ACC_ID1, Name = 'Invalid Account')
    };

    //WHEN - getValidAccounts is called
    ScvAccountValidator validator = new ScvAccountValidator();
    List<Account> validAccs = validator.getValidRecords(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(0, validAccs.size());
  }

  @IsTest
  public static void itShouldStripInvalidAccount_noName() {
    //GIVEN - an invalid account
    List<Account> accs = new List<Account>{ new Account(Id = ACC_ID1) };

    //WHEN - getValidAccounts is called
    ScvAccountValidator validator = new ScvAccountValidator();
    List<Account> validAccs = validator.getValidRecords(accs);

    //THEN
    Assert.areEqual(
      0,
      validAccs.size(),
      'The invalid account should not be returned'
    );
  }
}
