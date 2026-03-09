@IsTest
public with sharing class ScvGenericValidatorAccountTest {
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
    ScvRecordValidator validator = getScvRecordValidator();
    List<Account> validAccs = validator.getValidRecords(accs);

    //THEN - the valid account should be returned
    Assert.areEqual(1, validAccs.size(), 'Only 1 account should be returned');
    Assert.areEqual(ACC_ID1, validAccs[0].Id, 'Account 1 should be returned');
  }

  @SuppressWarnings('PMD.MethodNamingConventions') // false-positive
  @IsTest
  public static void itShouldStripInvalidAccount_nullId() {
    //GIVEN - an invalid account
    Id accId1;
    List<Account> accs = new List<Account>{
      new Account(Id = accId1, Name = 'Invalid Account')
    };

    //WHEN - getValidAccounts is called
    ScvRecordValidator validator = getScvRecordValidator();
    List<Account> validAccs = validator.getValidRecords(accs);

    //THEN - the invalid account should not be returned
    Assert.areEqual(
      0,
      validAccs.size(),
      'The invalid account should not be returned'
    );
  }

  @SuppressWarnings('PMD.MethodNamingConventions') // false-positive
  @IsTest
  public static void itShouldStripInvalidAccount_noName() {
    //GIVEN - an invalid account
    List<Account> accs = new List<Account>{ new Account(Id = ACC_ID1) };

    //WHEN - getValidAccounts is called
    ScvRecordValidator validator = getScvRecordValidator();
    List<Account> validAccs = validator.getValidRecords(accs);

    //THEN
    Assert.areEqual(
      0,
      validAccs.size(),
      'The invalid account should not be returned'
    );
  }

  private static ScvRecordValidator getScvRecordValidator() {
    return new ScvGenericValidator(
      Account.SObjectType,
      Account.Name,
      new Set<SObjectField>{},
      new Map<SObjectField, ScvRecordError.Type>{
        Account.Name => ScvRecordError.Type.NO_ACC_NAME
      }
    );
  }
}
