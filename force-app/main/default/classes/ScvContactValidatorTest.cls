@IsTest
public with sharing class ScvContactValidatorTest {
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final string CONTACT_ID1 = '003Pt00000VyG0HIAV';
  private static final string CONTACT_NAME1 = 'Contact1';
  private static final string CONTACT_EMAIL1 = 'test@test.com';

  @IsTest
  public static void itShouldValidateIdMissing() {
    //GIVEN
    Contact contact = new Contact(
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );

    //WHEN
    ScvContactValidator validator = new ScvContactValidator();
    List<Contact> validContacts = validator.getValidRecords(
      new List<Contact>{ contact }
    );

    //THEN
    Assert.areEqual(
      0,
      validContacts.size(),
      'No contacts should be returned - missing id'
    );
  }

  @IsTest
  public static void itShouldValidateLastNameMissing() {
    //GIVEN
    Contact contact = new Contact(Id = CONTACT_ID1);

    //WHEN
    ScvContactValidator validator = new ScvContactValidator();
    List<Contact> validContacts = validator.getValidRecords(
      new List<Contact>{ contact }
    );

    //THEN
    Assert.areEqual(
      0,
      validContacts.size(),
      'No contacts should be returned - missing last name'
    );
  }

  @IsTest
  public static void itShouldValidateLastNamePresentEmailMissing() {
    //GIVEN
    Contact contact = new Contact(Id = CONTACT_ID1, LastName = CONTACT_NAME1);

    //WHEN
    ScvContactValidator validator = new ScvContactValidator();
    List<Contact> validContacts = validator.getValidRecords(
      new List<Contact>{ contact }
    );
    List<ScvResolutionResult> result = validator.getResolutionResults();

    //THEN
    Assert.areEqual(
      0,
      validContacts.size(),
      'No contacts should be returned - missing email'
    );
    Assert.areEqual(1, result.size(), '1 resolution result should be returned');
    Assert.areEqual(
      CONTACT_ID1,
      result[0].Id,
      'The resolution result should have the correct id'
    );
    Assert.areEqual(
      '',
      result[0].masterCrmId,
      'The resolution result should not have a masterCrmId'
    );
    Assert.areEqual(
      '',
      result[0].resolvedRecordUid,
      'The resolution result should not have a resolvedUid'
    );
    Assert.areEqual(
      1,
      result[0].recordErrors.size(),
      '1 record error should be returned'
    );
    Assert.areEqual(
      String.valueOf(ScvRecordError.Type.NO_CON_EMAIL),
      result[0].recordErrors[0].errorStatusCode,
      'The record error should have the correct error code'
    );
    Assert.areEqual(
      ScvRecordError.CUSTOM_ERROR_CODE_TO_MSG.get(
        ScvRecordError.Type.NO_CON_EMAIL
      ),
      result[0].recordErrors[0].errorMessage,
      'The record error should have the correct error message'
    );
  }

  @IsTest
  public static void itShouldValidateLastNamePresentEmailPresent() {
    //GIVEN
    Contact contact = new Contact(
      Id = CONTACT_ID1,
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1,
      Email__c = CONTACT_EMAIL1
    );

    //WHEN
    ScvContactValidator validator = new ScvContactValidator();
    List<Contact> validContacts = validator.getValidRecords(
      new List<Contact>{ contact }
    );

    //THEN
    Assert.areEqual(1, validContacts.size(), '1 contact should be returned');
    Assert.areEqual(
      CONTACT_ID1,
      validContacts[0].Id,
      'The valid record should have the correct id'
    );
    Assert.areEqual(
      CONTACT_NAME1,
      validContacts[0].LastName,
      'The valid record should have the correct last name'
    );
    Assert.areEqual(
      CONTACT_EMAIL1,
      validContacts[0].Email__c,
      'The valid record should have the correct email'
    );
  }

  @IsTest
  public static void itShouldGetSObjectType() {
    Assert.areEqual(
      Contact.SObjectType,
      getContactValidator().getSObjectType(),
      'Contact should be returned'
    );
  }

  private static ScvContactValidator getContactValidator() {
    return new ScvContactValidator();
  }
}
