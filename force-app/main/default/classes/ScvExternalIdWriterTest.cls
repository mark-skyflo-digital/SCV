@IsTest
public with sharing class ScvExternalIdWriterTest {
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';
  private static final string ACC_UID1 = 'IUKO-000014';
  private static final string ACC_NAME1 = 'Test Acc 1';
  private static final string CON_LAST_NAME1 = 'Test Con 1';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id CON_ID1 = '003Pt00000VyA0HIAV';
  private static final ScvSourceSystem SOURCE_SYSTEM = ScvSourceSystem.BG;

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
}
