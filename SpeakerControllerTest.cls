@IsTest
public class SpeakerControllerTest {

    
      // TEST DATA SETUP (Runs once for all tests)
    
    @TestSetup
    static void setupData() {

        // Create Speakers
        Speaker__c speaker1 = new Speaker__c(
            Name = 'Kumar',
            Email__c = 'kumar@test.com',
            Bio__c = 'Apex Expert',
            Speciality_c__c = 'Apex'
        );

        Speaker__c speaker2 = new Speaker__c(
            Name = 'Ravi',
            Email__c = 'ravi@test.com',
            Bio__c = 'LWC Expert',
            Speciality_c__c = 'LWC'
        );

        insert new List<Speaker__c>{ speaker1, speaker2 };

        // Create Sessions
        Date sessionDate = Date.today().addDays(5);

        Session__c session1 = new Session__c(
            Name = 'Session 1',
            Session_Date__c = sessionDate,
            Start_Time__c = Time.newInstance(10, 0, 0, 0),
            End_Time__c   = Time.newInstance(11, 0, 0, 0)
        );

        Session__c session2 = new Session__c(
            Name = 'Session 2',
            Session_Date__c = sessionDate,
            Start_Time__c = Time.newInstance(11, 30, 0, 0),
            End_Time__c   = Time.newInstance(12, 30, 0, 0)
        );

        insert new List<Session__c>{ session1, session2 };
    }

    
      // TEST searchSpeakers()
    
    @IsTest
    static void testSearchSpeakers() {

        Test.startTest();

        List<Speaker__c> results =
            SpeakerController.searchSpeakers('Kumar', 'Apex');

        Test.stopTest();

        System.assertEquals(1, results.size(),
            'One speaker should be returned');

        System.assertEquals('Kumar', results[0].Name);
    }

   
       //TEST isSpeakerAvailable() – Available case
   
    @IsTest
    static void testSpeakerAvailable() {

        Speaker__c speaker =
            [SELECT Id FROM Speaker__c WHERE Name = 'Kumar' LIMIT 1];

        Date testDate = Date.today().addDays(5);

        Boolean available =
            SpeakerController.isSpeakerAvailable(speaker.Id, testDate);

        System.assertEquals(true, available,
            'Speaker should be available initially');
    }

    
     //  TEST getSessionsByDate()
    
    @IsTest
    static void testGetSessionsByDate() {

        Date testDate = Date.today().addDays(5);

        Test.startTest();
        List<Session__c> sessions =
            SpeakerController.getSessionsByDate(testDate);
        Test.stopTest();

        System.assertEquals(2, sessions.size(),
            'Two sessions should be returned for the date');
    }

   
      // TEST createAssignment() – SUCCESS CASE
   
    @IsTest
    static void testCreateAssignmentSuccess() {

        Speaker__c speaker =
            [SELECT Id FROM Speaker__c WHERE Name = 'Kumar' LIMIT 1];

        Session__c session =
            [SELECT Id FROM Session__c WHERE Name = 'Session 1' LIMIT 1];

        Test.startTest();
        SpeakerController.createAssignment(speaker.Id, session.Id);
        Test.stopTest();

        Integer countAssignments = [
            SELECT COUNT()
            FROM Speaker_Assignment__c
            WHERE Speaker__c = :speaker.Id
            AND Session__c = :session.Id
        ];

        System.assertEquals(1, countAssignments,
            'Speaker assignment should be created');
    }

    
     //  TEST createAssignment() – OVERLAP BLOCKED
    
    @IsTest
    static void testCreateAssignmentOverlapBlocked() {

        Speaker__c speaker =
            [SELECT Id FROM Speaker__c WHERE Name = 'Kumar' LIMIT 1];

        List<Session__c> sessions =
            [SELECT Id FROM Session__c ORDER BY Start_Time__c];

        // First assignment
        SpeakerController.createAssignment(
            speaker.Id,
            sessions[0].Id
        );

        Boolean exceptionThrown = false;

        // Try overlapping assignment
        try {
            SpeakerController.createAssignment(
                speaker.Id,
                sessions[0].Id
            );
        } catch (AuraHandledException ex) {
            exceptionThrown = true;
            System.assert(
                ex.getMessage().contains('overlapping'),
                'Overlap exception should be thrown'
            );
        }

        System.assertEquals(true, exceptionThrown,
            'Overlap should be blocked');
    }

    
      // TEST createAssignment() – NULL INPUTS
   
    @IsTest
static void testCreateAssignmentNullInputs() {

    Test.startTest();

    try {
        SpeakerController.createAssignment(null, null);
        System.assert(false, 'Exception should have been thrown');
    } catch (AuraHandledException ex) {
        System.assert(
            ex.getMessage().contains('required'),
            'Required fields exception expected'
        );
    }

    Test.stopTest();
}
}