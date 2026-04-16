@IsTest
public with sharing class ScvGenericValidatorTest {
  @SuppressWarnings('PMD.AvoidHardcodingId')
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId')
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final string CONTACT_ID1 = '003Pt00000VyG0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final string CONTACT_ID2 = '003Pt00000VyH0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final string CONTACT_ID3 = '003Pt00000VyI0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final string CONTACT_ID4 = '003Pt00000VyJ0HIAV';
  private static final string CONTACT_NAME1 = 'Contact1';
  private static final string CONTACT_NAME2 = 'Contact2';
  private static final string CONTACT_EMAIL1 = 'test@test.com';
  private static final string CONTACT_EMAIL2 = 'test1@test.com';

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
  @IsTest
  public static void itShouldValidateIdMissing() {
    //GIVEN
    Contact contact = new Contact(
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1
    );

    //WHEN
    ScvRecordValidator validator = getScvGenericValidator();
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
    ScvRecordValidator validator = getScvGenericValidator();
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
    ScvRecordValidator validator = getScvGenericValidator();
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
      ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_EMAIL),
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
    ScvRecordValidator validator = getScvGenericValidator();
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
      getScvGenericValidator().getSObjectType(),
      'Contact should be returned'
    );
  }

  @IsTest
  public static void itShouldGetRecordIdentifierField() {
    Assert.areEqual(
      String.valueOf(Contact.Email__c),
      getScvGenericValidator().getRecordIdentifierField(),
      'Correct Contact identifier field should be returned'
    );
  }

  @IsTest
  public static void itShouldValidateStandardFields() {
    //GIVEN
    Set<SObjectField> expectedFields = new Set<SObjectField>{
      Contact.LastName,
      Contact.Email__c
    };

    //WHEN
    Set<SObjectField> actualFields = getScvGenericValidator().fieldsToValidate;

    //THEN
    Assert.areEqual(
      expectedFields,
      actualFields,
      'Standard field validation should be returned'
    );
  }

  @IsTest
  public static void itShouldValidateAdditionalFields() {
    //GIVEN
    Set<SObjectField> standardFields = new Set<SObjectField>{
      Contact.LastName,
      Contact.Email__c
    };
    Set<SObjectField> additionalFields = new Set<SObjectField>{
      Contact.FirstName
    };
    Set<SObjectField> expectedFields = new Set<SObjectField>();
    expectedFields.addAll(standardFields);
    expectedFields.addAll(additionalFields);

    //WHEN
    Set<SObjectField> actualFields = getScvGenericValidator(additionalFields)
      .fieldsToValidate;

    //THEN
    Assert.areEqual(
      expectedFields,
      actualFields,
      'Standard + additional field validation should be returned'
    );
  }

  @IsTest
  public static void itShouldProduceMultipleFieldValidationStandardValidation() {
    //GIVEN
    Contact con1 = new Contact(Id = CONTACT_ID1);
    Contact con2 = new Contact(Id = CONTACT_ID2, LastName = CONTACT_NAME1);
    Set<String> expectedValidationFailures1 = new Set<String>{
      'LastName',
      'Email__c'
    };
    Set<String> expectedValidationFailures2 = new Set<String>{ 'Email__c' };

    //WHEN
    ScvRecordValidator validator = getScvGenericValidator();
    List<Contact> validContacts = validator.getValidRecords(
      new List<Contact>{ con1, con2 }
    );
    List<ScvResolutionResult> results = validator.getResolutionResults();

    //THEN
    Assert.areEqual(
      0,
      validContacts.size(),
      'No valid contacts should be returned'
    );
    Assert.areEqual(
      2,
      results.size(),
      '2 resolution result should be returned'
    );
    ScvResolutionResult result1;
    ScvResolutionResult result2;
    if (results[0].Id == CONTACT_ID1) {
      result1 = results[0];
      result2 = results[1];
    } else {
      result1 = results[1];
      result2 = results[0];
    }
    //Rec 1
    Assert.areEqual(
      '',
      result1.masterCrmId,
      'The resolution result should not have a masterCrmId'
    );
    Assert.areEqual(
      '',
      result1.resolvedRecordUid,
      'The resolution result should not have a resolvedUid'
    );
    Assert.areEqual(
      1,
      result1.recordErrors.size(),
      '1 record error should be returned'
    );
    ScvRecordError error1 = result1.recordErrors[0];
    Assert.areEqual(
      ScvRecordError.Type.REC_VAL_MULTI.toString(),
      error1.errorStatusCode,
      'The record error should have the correct error code'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(
        ScvRecordError.Type.REC_VAL_MULTI
      ),
      error1.errorMessage,
      'The record error should have the correct error message'
    );
    Assert.areEqual(
      expectedValidationFailures1.size(),
      error1.errorFields.size(),
      'The record error should have the correct number of error fields'
    );
    Assert.areEqual(
      expectedValidationFailures1,
      new Set<String>(error1.errorFields),
      'The record error should have the correct error fields'
    );
    //Rec 2
    Assert.areEqual(
      '',
      result2.masterCrmId,
      'The resolution result should not have a masterCrmId'
    );
    Assert.areEqual(
      '',
      result2.resolvedRecordUid,
      'The resolution result should not have a resolvedUid'
    );
    Assert.areEqual(
      1,
      result2.recordErrors.size(),
      '1 record error should be returned'
    );
    ScvRecordError error2 = result2.recordErrors[0];
    Assert.areEqual(
      ScvRecordError.Type.NO_CON_EMAIL.toString(),
      error2.errorStatusCode,
      'The record error should have the correct error code'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(ScvRecordError.Type.NO_CON_EMAIL),
      error2.errorMessage,
      'The record error should have the correct error message'
    );
    Assert.areEqual(
      expectedValidationFailures2.size(),
      error2.errorFields.size(),
      'The record error should have the correct number of error fields'
    );
    Assert.areEqual(
      expectedValidationFailures2,
      new Set<String>(error2.errorFields),
      'The record error should have the correct error fields'
    );
  }

  @IsTest
  public static void itShouldProduceMultipleFieldValidationCustomValidation() {
    //GIVEN
    Contact con1 = new Contact(Id = CONTACT_ID1);
    Contact con2 = new Contact(Id = CONTACT_ID2, LastName = CONTACT_NAME1);
    Contact con3 = new Contact(
      Id = CONTACT_ID3,
      LastName = CONTACT_NAME1,
      Email__c = CONTACT_EMAIL1
    );
    Contact con4 = new Contact(
      Id = CONTACT_ID4,
      LastName = CONTACT_NAME1,
      FirstName = 'Test',
      Email__c = CONTACT_EMAIL1
    );
    Set<String> expectedValidationFailures1 = new Set<String>{
      'LastName',
      'Email__c',
      'FirstName'
    };
    Set<String> expectedValidationFailures2 = new Set<String>{
      'Email__c',
      'FirstName'
    };
    Set<String> expectedValidationFailures3 = new Set<String>{ 'FirstName' };

    Set<SObjectField> customValidation = new Set<SObjectField>{
      Contact.FirstName
    };

    //WHEN
    ScvRecordValidator validator = getScvGenericValidator(customValidation);
    List<Contact> validContacts = validator.getValidRecords(
      new List<Contact>{ con1, con2, con3, con4 }
    );
    List<ScvResolutionResult> results = validator.getResolutionResults();

    //THEN
    Assert.areEqual(
      1,
      validContacts.size(),
      '1 valid contacts should be returned'
    );
    Assert.areEqual(
      CONTACT_ID4,
      validContacts[0].Id,
      'The valid contact should have the correct Id'
    );

    Assert.areEqual(
      3,
      results.size(),
      '3 resolution result should be returned'
    );
    ScvResolutionResult result1;
    ScvResolutionResult result2;
    ScvResolutionResult result3;
    for (ScvResolutionResult result : results) {
      if (result.Id == CONTACT_ID1) {
        result1 = result;
      } else if (result.Id == CONTACT_ID2) {
        result2 = result;
      } else if (result.Id == CONTACT_ID3) {
        result3 = result;
      }
    }
    //Rec 1
    Assert.areEqual(
      '',
      result1.masterCrmId,
      'The resolution result should not have a masterCrmId'
    );
    Assert.areEqual(
      '',
      result1.resolvedRecordUid,
      'The resolution result should not have a resolvedUid'
    );
    Assert.areEqual(
      1,
      result1.recordErrors.size(),
      '1 record error should be returned'
    );
    ScvRecordError error1 = result1.recordErrors[0];
    Assert.areEqual(
      ScvRecordError.Type.REC_VAL_MULTI.toString(),
      error1.errorStatusCode,
      'The record error should have the correct error code'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(
        ScvRecordError.Type.REC_VAL_MULTI
      ),
      error1.errorMessage,
      'The record error should have the correct error message'
    );
    Assert.areEqual(
      expectedValidationFailures1.size(),
      error1.errorFields.size(),
      'The record error should have the correct number of error fields'
    );
    Assert.areEqual(
      expectedValidationFailures1,
      new Set<String>(error1.errorFields),
      'The record error should have the correct error fields'
    );
    //Rec 2
    Assert.areEqual(
      '',
      result2.masterCrmId,
      'The resolution result should not have a masterCrmId'
    );
    Assert.areEqual(
      '',
      result2.resolvedRecordUid,
      'The resolution result should not have a resolvedUid'
    );
    Assert.areEqual(
      1,
      result2.recordErrors.size(),
      '1 record error should be returned'
    );
    ScvRecordError error2 = result2.recordErrors[0];
    Assert.areEqual(
      ScvRecordError.Type.REC_VAL_MULTI.toString(),
      error2.errorStatusCode,
      'The record error should have the correct error code'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(
        ScvRecordError.Type.REC_VAL_MULTI
      ),
      error2.errorMessage,
      'The record error should have the correct error message'
    );
    Assert.areEqual(
      expectedValidationFailures2.size(),
      error2.errorFields.size(),
      'The record error should have the correct number of error fields'
    );
    Assert.areEqual(
      expectedValidationFailures2,
      new Set<String>(error2.errorFields),
      'The record error should have the correct error fields'
    );

    //Rec 3
    Assert.areEqual(
      '',
      result3.masterCrmId,
      'The resolution result should not have a masterCrmId'
    );
    Assert.areEqual(
      '',
      result3.resolvedRecordUid,
      'The resolution result should not have a resolvedUid'
    );
    Assert.areEqual(
      1,
      result3.recordErrors.size(),
      '1 record error should be returned'
    );
    ScvRecordError error3 = result3.recordErrors[0];
    Assert.areEqual(
      ScvRecordError.Type.REC_GEN_ERROR.toString(),
      error3.errorStatusCode,
      'The record error should have the correct error code'
    );
    Assert.areEqual(
      ScvRecordError.customErrorCodeToMsg.get(
        ScvRecordError.Type.REC_GEN_ERROR
      ),
      error3.errorMessage,
      'The record error should have the correct error message'
    );
    Assert.areEqual(
      expectedValidationFailures3.size(),
      error3.errorFields.size(),
      'The record error should have the correct number of error fields'
    );
    Assert.areEqual(
      expectedValidationFailures3,
      new Set<String>(error3.errorFields),
      'The record error should have the correct error fields'
    );
  }

  //UTILS
  private static ScvGenericValidator getScvGenericValidator() {
    return new ScvGenericValidator(
      Contact.SObjectType,
      Contact.Email__c,
      new Set<SObjectField>{ Contact.LastName, Contact.Email__c },
      new Map<SObjectField, ScvRecordError.Type>{
        Contact.Email__c => ScvRecordError.Type.NO_CON_EMAIL,
        Contact.LastName => ScvRecordError.Type.NO_CON_NAME
      }
    );
  }

  private static ScvGenericValidator getScvGenericValidator(
    Set<SObjectField> fieldsToValidate
  ) {
    Set<SObjectField> allFields = new Set<SObjectField>{
      Contact.LastName,
      Contact.Email__c
    };
    allFields.addAll(fieldsToValidate);
    return new ScvGenericValidator(
      Contact.SObjectType,
      Contact.Email__c,
      allFields,
      new Map<SObjectField, ScvRecordError.Type>{
        Contact.Email__c => ScvRecordError.Type.NO_CON_EMAIL,
        Contact.LastName => ScvRecordError.Type.NO_CON_NAME
      }
    );
  }
}
