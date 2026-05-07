@IsTest
public with sharing class ScvTestUtils {
  public static final String INTEGRATION_USER_PROFILE_NAME = 'Innovate UK - ETL/Data Migration';
  public static final String INTEGRATION_USER_ROLE_NAME = 'Business Intelligence';
  public static final String INTEGRATION_USER_PERM_FIELDS_NAME = 'SCV_UID_Resolution_Fields_Integration';
  public static final String INTEGRATION_USER_PERM_BG_ENDPOINT_NAME = 'SCV_UID_Resolution_Endpoint_Access_BG';
  public static final String STANDARD_USER_PROFILE_NAME = 'Standard User';
  public static String integrationUserUsername =
    'scv.integration.' +
    String.valueOf(Math.mod(Crypto.getRandomLong(), 100000000)) +
    '@test.com';
  public static String standardUserUsername =
    'standard.' +
    String.valueOf(Math.mod(Crypto.getRandomLong(), 100000000)) +
    '@test.com';

  @future
  private static void createUserWithScvIntegrationPerms() {
    List<Profile> p = [
      SELECT Id
      FROM Profile
      WHERE Name = :INTEGRATION_USER_PROFILE_NAME
      LIMIT 1
    ];
    List<UserRole> r = [
      SELECT Id
      FROM UserRole
      WHERE Name = :INTEGRATION_USER_ROLE_NAME
      LIMIT 1
    ];
    User testUser = new User(
      Username = integrationUserUsername,
      ProfileId = p[0].Id,
      UserRoleId = r[0].Id,
      LastName = 'Test User',
      IsActive = true,
      Email = 'scv.integration@test.com',
      Alias = 'scvint',
      TimeZoneSidKey = 'Europe/London',
      LocaleSidKey = 'en_GB',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US'
    );
    insert testUser;
    List<PermissionSet> ps1 = [
      SELECT Id
      FROM PermissionSet
      WHERE Name = :INTEGRATION_USER_PERM_FIELDS_NAME
      LIMIT 1
    ];
    List<PermissionSet> ps2 = [
      SELECT Id
      FROM PermissionSet
      WHERE Name = :INTEGRATION_USER_PERM_BG_ENDPOINT_NAME
      LIMIT 1
    ];
    assignPsToUser(testUser.Id, ps1[0].Id);
    assignPsToUser(testUser.Id, ps2[0].Id);
  }

  @future
  private static void createUserWithNoPerms() {
    List<Profile> p = [
      SELECT Id
      FROM Profile
      WHERE Name = :STANDARD_USER_PROFILE_NAME
      LIMIT 1
    ];
    User testUser = new User(
      Username = standardUserUsername,
      ProfileId = p[0].Id,
      LastName = 'Test User',
      IsActive = true,
      Email = 'scv.standard@test.com',
      Alias = 'scvstd',
      TimeZoneSidKey = 'Europe/London',
      LocaleSidKey = 'en_GB',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US'
    );
    insert testUser;
  }

  public static User getTestUserWithScvIntegrationPerms() {
    Test.startTest();
    createUserWithScvIntegrationPerms();
    Test.stopTest();
    List<User> testUser = [
      SELECT Id
      FROM User
      WHERE Username = :ScvTestUtils.integrationUserUsername
      LIMIT 1
    ];
    return testUser[0];
  }

  public static User getTestUserWithNoPerms() {
    Test.startTest();
    createUserWithNoPerms();
    Test.stopTest();
    List<User> testUser = [
      SELECT Id
      FROM User
      WHERE Username = :ScvTestUtils.standardUserUsername
      LIMIT 1
    ];
    return testUser[0];
  }

  public static void assignPsToUser(Id userId, Id psId) {
    PermissionSetAssignment psa = new PermissionSetAssignment(
      AssigneeId = userId,
      PermissionSetId = psId
    );
    insert psa;
  }

  @IsTest
  public static void itShouldInsertTheIntegrationTestUserSuccessfully() {
    User testUser = getTestUserWithScvIntegrationPerms();
    Assert.isNotNull(testUser, 'Test user should not be null');
    List<User> testUsers = [SELECT Id FROM User WHERE Id = :testUser.Id];
    Assert.areEqual(
      1,
      testUsers.size(),
      'The test user should exist in the db'
    );
  }

  @IsTest
  public static void itShouldInsertTheStandardTestUserSuccessfully() {
    User testUser = getTestUserWithNoPerms();
    Assert.isNotNull(testUser, 'Test user should not be null');
    List<User> testUsers = [SELECT Id FROM User WHERE Id = :testUser.Id];
    Assert.areEqual(
      1,
      testUsers.size(),
      'The test user should exist in the db'
    );
  }
}
