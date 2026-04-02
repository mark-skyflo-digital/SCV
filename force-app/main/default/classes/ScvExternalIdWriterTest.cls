@IsTest
public with sharing class ScvExternalIdWriterTest {
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID1 = '001Pt00000ADuYyIAL';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final Id ACC_ID2 = '001Pt00000BDuYyIAL';
  private static final string ACC_UID1 = 'IUKO-000014';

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
    ScvExternalIdWriter writer = new ScvExternalIdWriter(
      Account.SObjectType,
      new List<ScvResolutionResult>{ result },
      'SCV-BG'
    );
    List<External_ID__c> externalIds = writer.createAccountExternalIds();

    //THEN
    String expectedCompKey = String.format(
      '{0}_{1}_{2}',
      new List<string>{ ACC_ID2, ACC_ID1, 'SCV-BG' }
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
    String sourceSystem = 'SCV-BG';

    //WHEN
    ScvExternalIdWriter writer = new ScvExternalIdWriter(
      Account.SObjectType,
      new List<ScvResolutionResult>{ result },
      sourceSystem
    );

    String compKey = writer.getCompositeKey(result);

    //THEN
    Assert.areEqual(
      String.format(
        '{0}_{1}_{2}',
        new List<string>{ ACC_ID2, ACC_ID1, sourceSystem }
      ),
      compKey,
      'Composite key should be in the expected format'
    );
  }
}
