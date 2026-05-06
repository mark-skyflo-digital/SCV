@IsTest
public with sharing class ScvContactSelectorTest {
  private static final String CONTACT_NAME1 = 'Test Contact 1';
  private static final String CONTACT_NAME2 = 'Test Contact 2';
  private static final String CONTACT_NAME3 = 'Test Contact 3';
  private static final String CONTACT_NAME4 = 'Test Contact 1';
  private static final String CONTACT_NAME5 = 'Test Contact 2';
  private static final String CONTACT_NAME6 = 'Test Contact 3';
  private static final String CONTACT_EMAIL1 = 'test1@test.com';
  private static final String CONTACT_EMAIL2 = 'test2@test.com';
  private static final String CONTACT_EMAIL3 = 'test3@test.com';
  private static final String CONTACT_EMAIL4 = 'test4@test.com';
  private static final String CONTACT_EMAIL5 = 'test5@test.com';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID1 = '003Pt00000VyA0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID2 = '003Pt00000VyB0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID3 = '003Pt00000VyC0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID4 = '003Pt00000VyD0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID5 = '003Pt00000VyE0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID6 = '003Pt00000VyF0HIAV';
  @SuppressWarnings('PMD.AvoidHardcodingId') //appropriate in this case
  private static final String CONTACT_ID7 = '003Pt00000VyG0HIAV';

  @IsTest
  public static void itShouldGetCreatedContacts() {
    //GIVEN
    User testUser = ScvTestUtils.getTestUserWithScvIntegrationPerms();
    Account acc = new Account(Name = 'Test Account');
    insert acc;
    Contact con1 = new Contact(
      LastName = CONTACT_NAME1,
      Email = CONTACT_EMAIL1,
      AccountId = acc.Id
    );
    Contact con2 = new Contact(
      LastName = CONTACT_NAME2,
      Email = CONTACT_EMAIL2,
      AccountId = acc.Id
    );
    List<Contact> contacts = new List<Contact>{ con1, con2 };
    insert contacts;

    //WHEN
    List<Contact> createdContacts;
    System.runAs(testUser) {
      ScvContactSelector selector = getSelector();
      createdContacts = selector.getCreatedRecords(new Set<Id>{ con1.Id });
    }

    //THEN
    System.Assert.areEqual(1, createdContacts.size());
    System.Assert.areEqual(con1.Id, createdContacts[0].Id);
  }

  @IsTest
  public static void itShouldGetSObjectType() {
    Assert.areEqual(
      Contact.SObjectType,
      getSelector().getSObjectType(),
      'Contact should be returned'
    );
  }

  private static ScvContactSelector getSelector() {
    return new ScvContactSelector();
  }
}
