@IsTest
public with sharing class ScvExternalIdWriterTest {
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';
  private static final string ACC_UID1 = 'IUKO-000014';
  private static final string ACC_NAME1 = 'Test Acc 1';
  private static final string CON_FIRST_NAME1 = 'Test';
  private static final string CON_LAST_NAME1 = 'Test Con 1';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id CON_ID1 = '003Pt00000VyA0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id CON_ID2 = '003Pt00000WwA0HIAV';
  private static final ScvSourceSystem SOURCE_SYSTEM = ScvSourceSystem.BG;
  private static final string SERIALIZED_PERSON_ACCOUNT_STR =
    '{"attributes":{"type":"Account","url":"/services/data/v66.0/sobjects/Account/001Pt00000bQQj2IAG"},"Id":"' +
    ACC_ID1 +
    '","PersonContactId":"' +
    CON_ID1 +
    '","FirstName":"' +
    CON_FIRST_NAME1 +
    '","LastName":"' +
    CON_LAST_NAME1 +
    '"}';

  @IsTest
  public static void itShouldCreateAccountExternalId() {
    //GIVEN
    ScvResolutionResult result = new ScvResolutionResult(
      ACC_ID1,
      ACC_UID1,
      ACC_ID2,
      new List<ScvRecordError>()
    );

    //WHEN
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      SOURCE_SYSTEM,
      new List<ScvResolutionResult>{ result }
    );
    writer.processExternalIds(false);
    List<External_ID__c> externalIds = writer.externalIds;

    //THEN
    String expectedCompKey = String.format(
      '{0}_{1}_{2}',
      new List<string>{ ACC_ID2, ACC_ID1, String.valueOf(SOURCE_SYSTEM) }
    );
    Assert.areEqual(1, externalIds.size(), 'Should have 1 external id');
    Assert.areEqual(
      expectedCompKey,
      externalIds[0].Account_Composite_Key__c,
      'Composite key should be in the expected format'
    );
    Assert.areEqual(
      ACC_ID2,
      externalIds[0].Account__c,
      'Account Id should match the target account'
    );
    Assert.areEqual(
      ACC_ID1,
      externalIds[0].Ext_Id__c,
      'External Id should match the service account'
    );
  }

  @IsTest
  public static void itShouldGetCompositeKey() {
    //GIVEN
    ScvResolutionResult result = new ScvResolutionResult(
      ACC_ID1,
      ACC_UID1,
      ACC_ID2,
      new List<ScvRecordError>()
    );

    //WHEN
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      SOURCE_SYSTEM,
      new List<ScvResolutionResult>{ result }
    );

    String compKey = writer.getCompositeKey(result);

    //THEN
    Assert.areEqual(
      String.format(
        '{0}_{1}_{2}',
        new List<string>{ ACC_ID2, ACC_ID1, String.valueOf(SOURCE_SYSTEM) }
      ),
      compKey,
      'Composite key should be in the expected format'
    );
  }

  @IsTest
  public static void itShouldCreateSkipErrorResults() {
    //GIVEN
    ScvResolutionResult result = new ScvResolutionResult(
      ACC_ID1,
      '',
      '',
      new List<ScvRecordError>{
        new ScvRecordError('Error message', 'ERR', new List<String>{ 'Name' })
      }
    );

    //WHEN
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      SOURCE_SYSTEM,
      new List<ScvResolutionResult>{ result }
    );
    writer.processExternalIds(false);
    List<External_ID__c> externalIds = writer.externalIds;

    //THEN
    Assert.areEqual(
      0,
      externalIds.size(),
      'Should have zero external ids - skipped due to error'
    );
  }

  @IsTest
  public static void itShouldHandleEmptyReadExternalIds() {
    //GIVEN

    //WHEN
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      SOURCE_SYSTEM,
      new List<ScvResolutionResult>()
    );

    List<External_ID__c> externalIds = writer.externalIds;

    //THEN
    Assert.areEqual(
      0,
      externalIds.size(),
      'Should have zero external ids - skipped due to error'
    );
  }

  @IsTest
  public static void itShouldProcessExternalIdsIntegration() {
    //GIVEN
    ///a db account
    Account acc1 = new Account(Name = ACC_NAME1);
    insert acc1;
    acc1 = [SELECT Id, SCV_UID__c FROM Account WHERE Id = :acc1.Id];

    ///a db contact
    Contact con1 = new Contact(LastName = CON_LAST_NAME1, AccountId = acc1.Id);
    insert con1;

    //an acc resolution result
    ScvResolutionResult result = new ScvResolutionResult(
      ACC_ID1,
      acc1.SCV_UID__c,
      acc1.Id,
      new List<ScvRecordError>()
    );

    //a con resolution result
    ScvResolutionResult result2 = new ScvResolutionResult(
      CON_ID1,
      con1.SCV_UID__c,
      con1.Id,
      new List<ScvRecordError>()
    );

    //WHEN
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      SOURCE_SYSTEM,
      new List<ScvResolutionResult>{ result, result2 }
    );
    writer.processExternalIds(true);

    //THEN
    List<External_ID__c> externalIds = [
      SELECT
        Id,
        Ext_Id__c,
        Account__c,
        Contact__c,
        Account_Composite_Key__c,
        Contact_Composite_Key__c
      FROM External_ID__c
    ];
    String expectedAcc1CompKey = getCompKey(acc1.Id, ACC_ID1, SOURCE_SYSTEM);
    String expectedCon1CompKey = getCompKey(con1.Id, CON_ID1, SOURCE_SYSTEM);

    Assert.areEqual(2, externalIds.size(), 'Should have 2 external id');
    External_ID__c accExtId;
    External_ID__c conExtId;

    for (External_ID__c extId : externalIds) {
      if (extId.Account__c != null) {
        accExtId = extId;
      } else if (extId.Contact__c != null) {
        conExtId = extId;
      }
    }
    //Acc
    Assert.areEqual(
      expectedAcc1CompKey,
      accExtId.Account_Composite_Key__c,
      'Composite key should be in the expected format'
    );
    Assert.areEqual(
      acc1.Id,
      accExtId.Account__c,
      'Record Id should match the target record'
    );
    Assert.areEqual(
      ACC_ID1,
      accExtId.Ext_Id__c,
      'External Id should match the service record'
    );
    //Con
    Assert.areEqual(
      expectedCon1CompKey,
      conExtId.Contact_Composite_Key__c,
      'Composite key should be in the expected format'
    );
    Assert.areEqual(
      con1.Id,
      conExtId.Contact__c,
      'Recorc Id should match the target record'
    );
    Assert.areEqual(
      CON_ID1,
      conExtId.Ext_Id__c,
      'External Id should match the service record'
    );
  }

  @IsTest
  public static void itShouldGetConPersonAccountEleIdToAccountEleId() {
    //GIVEN - a person account and result
    Account acc = (Account) JSON.deserialize(
      SERIALIZED_PERSON_ACCOUNT_STR,
      Account.class
    );
    acc.recordTypeId = getPersonAccountRtId();

    ScvResolutionResult resResult = new ScvResolutionResult(
      CON_ID2,
      'IUKP-00023',
      CON_ID1,
      new List<ScvRecordError>()
    );
    List<ScvResolutionResult> resResults = new List<ScvResolutionResult>{
      resResult
    };
    Contact personAccountContactElement = new Contact(
      Id = CON_ID1,
      LastName = CON_LAST_NAME1,
      FirstName = CON_FIRST_NAME1,
      AccountId = ACC_ID1
    );

    List<Contact> personAccountContactElements = new List<Contact>{
      personAccountContactElement
    };

    //WHEN - the service is called
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      ScvSourceSystem.BG,
      resResults
    );
    writer.personAccountContactElements = personAccountContactElements;
    Map<Id, Id> conPersonAccountEleIdToAccountEleId = writer.getConPersonAccountEleIdToAccountEleId();

    //THEN - the correct person account element id is returned
    Assert.isTrue(
      conPersonAccountEleIdToAccountEleId.containsKey(CON_ID1),
      'The Contact Id should be in the map'
    );
    Assert.areEqual(
      ACC_ID1,
      conPersonAccountEleIdToAccountEleId.get(CON_ID1),
      'The Contact Id should yield the AccountId for that Person Account Contact element'
    );
  }

  @IsTest
  public static void itShouldProcessExternalIdsWithPersonAccountsIntegration() {
    //GIVEN - a person account
    Account personAccount = new Account(
      FirstName = CON_FIRST_NAME1,
      LastName = CON_LAST_NAME1,
      RecordTypeId = getPersonAccountRtId()
    );
    insert personAccount;
    personAccount = [
      SELECT Id, PersonContactId, SCV_UID__c, SCV_UID__pc
      FROM Account
      WHERE Id = :personAccount.Id
    ];
    /// a resolution result matched to the contact element of a person account
    ScvResolutionResult resResult1 = new ScvResolutionResult(
      CON_ID1, // source system id
      personAccount.SCV_UID__pc, // a uid
      personAccount.PersonContactId, // master crm id
      new List<ScvRecordError>()
    );
    //An Account
    Account acc = new Account(Name = ACC_NAME1);
    insert acc;
    /// a resolution result matched to an account
    ScvResolutionResult resResult2 = new ScvResolutionResult(
      ACC_ID1,
      'IUKO-2323',
      acc.Id,
      new List<ScvRecordError>()
    );

    //A contact
    Contact con = new Contact(LastName = 'TestContac', AccountId = acc.Id);
    insert con;
    /// a resolution result matched to a contact
    ScvResolutionResult resResult3 = new ScvResolutionResult(
      CON_ID2,
      'IUKP-2323',
      con.Id,
      new List<ScvRecordError>()
    );

    /// a resolution result matched to the account element of a person account
    ScvResolutionResult resResult4 = new ScvResolutionResult(
      ACC_ID1, // source system id
      personAccount.SCV_UID__c, // a uid
      personAccount.Id, // master crm id
      new List<ScvRecordError>()
    );

    //WHEN
    ScvExternalIdWriter writer = getScvExternalIdWriter(
      ScvSourceSystem.BG,
      new List<ScvResolutionResult>{
        resResult1,
        resResult2,
        resResult3,
        resResult4
      }
    );
    writer.processExternalIds(false);
    List<External_ID__c> results = writer.externalIds;

    //THEN
    Assert.areEqual(4, results.size(), 'Four results are expected');
    //Person Account Result - contact element
    ///this external Id concerns a result matching to the contact element
    //of a person account, and should be re-pointed to set account fields
    ///ignoring the contact fields
    External_ID__c result = results[0];
    Assert.areEqual(
      CON_ID1,
      result.Ext_ID__c,
      'The External Id value should be the source system id'
    );
    Assert.areEqual(
      personAccount.Id,
      result.Account__c,
      'The External Id Account__c should be the expected value'
    );
    Assert.isNotNull(
      result.Account_Composite_Key__c,
      'The External Id Account_Composite_Key__c should not be null'
    );

    Assert.isNull(
      result.Contact__c,
      'The External Id Contact__c should be null'
    );
    Assert.isNull(
      result.Contact_Composite_Key__c,
      'The External Id Contact_Composite_Key__c should be null'
    );
    //Account Result
    External_ID__c result1 = results[1];
    Assert.areEqual(
      ACC_ID1,
      result1.Ext_ID__c,
      'The External Id value should be the source system id'
    );
    Assert.areEqual(
      acc.Id,
      result1.Account__c,
      'The External Id Account__c should be the expected value'
    );
    Assert.isNotNull(
      result1.Account_Composite_Key__c,
      'The External Id Account_Composite_Key__c should not be null'
    );

    Assert.isNull(
      result1.Contact__c,
      'The External Id Contact__c should be null'
    );
    Assert.isNull(
      result1.Contact_Composite_Key__c,
      'The External Id Contact_Composite_Key__c should be null'
    );
    //Contact Result
    External_ID__c result2 = results[2];
    Assert.areEqual(
      CON_ID2,
      result2.Ext_ID__c,
      'The External Id value should be the source system id'
    );
    Assert.isNull(
      result2.Account__c,
      'The External Id Account__c should not be set'
    );
    Assert.isNull(
      result2.Account_Composite_Key__c,
      'The External Id Account_Composite_Key__c should not be set'
    );

    Assert.areEqual(
      con.Id,
      result2.Contact__c,
      'The External Id Contact__c should be the expected value'
    );
    Assert.isNotNull(
      result2.Contact_Composite_Key__c,
      'The External Id Contact_Composite_Key__c should not be null'
    );
    //Person Account Result - account element
    ///this external Id concerns a result matching to the account element
    //of a person account, and should remain unchanged in setting the
    //external id's account fields
    External_ID__c result3 = results[3];
    Assert.areEqual(
      ACC_ID1,
      result3.Ext_ID__c,
      'The External Id value should be the source system id'
    );
    Assert.areEqual(
      personAccount.Id,
      result3.Account__c,
      'The External Id Account__c should be the expected value'
    );
    Assert.isNotNull(
      result3.Account_Composite_Key__c,
      'The External Id Account_Composite_Key__c should not be null'
    );

    Assert.isNull(
      result3.Contact__c,
      'The External Id Contact__c should be null'
    );
    Assert.isNull(
      result3.Contact_Composite_Key__c,
      'The External Id Contact_Composite_Key__c should be null'
    );
  }

  //utils
  private static string getCompKey(
    Id masterCrmId,
    Id childCrmId,
    ScvSourceSystem sourceSystem
  ) {
    return String.format(
      '{0}_{1}_{2}',
      new List<string>{
        masterCrmId.to15(),
        childCrmId,
        String.valueOf(sourceSystem)
      }
    );
  }

  private static ScvExternalIdWriter getScvExternalIdWriter(
    ScvSourceSystem sourceSystem,
    List<ScvResolutionResult> resResults
  ) {
    return new ScvExternalIdWriter(sourceSystem, resResults);
  }

  private static id getPersonAccountRtId() {
    Id result = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('PersonAccount')
      .getRecordTypeId();
    return result;
  }
}
