public with sharing class SpeakerController {

     @AuraEnabled(cacheable=true)
    public static List<Speaker__c> searchSpeakers(String name, String speciality) {

        String nameFilter = '%' + (String.isBlank(name) ? '' : name) + '%';
        String specialityFilter = '%' + (String.isBlank(speciality) ? '' : speciality) + '%';

        String baseQuery =
            'SELECT Id, Name, Email__c, Bio__c, Speciality_c__c ' +
            'FROM Speaker__c WHERE Name LIKE :nameFilter';

       if (!String.isBlank(speciality)) {
    baseQuery += ' AND Speciality_c__c = :speciality';
}

        baseQuery += ' ORDER BY Name';

        return Database.query(baseQuery);
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isSpeakerAvailable(Id speakerId, Date dateSelected) {
        if (speakerId == null || dateSelected == null) {
            return false;
        }

        Integer countAssignments = [
            SELECT COUNT()
            FROM Speaker_Assignment__c
            WHERE Speaker__c = :speakerId
            AND Session__r.Session_Date__c = :dateSelected
        ];

        return countAssignments == 0;
    }
    @AuraEnabled(cacheable=true)
    public static List<Session__c> getSessionsByDate(Date sessionDate) {
    if (sessionDate == null) {
        return new List<Session__c>();
    }

    return [
        SELECT Id, Name, Start_Time__c, End_Time__c
        FROM Session__c
        WHERE Session_Date__c = :sessionDate
        ORDER BY Start_Time__c
    ];
}

    @AuraEnabled
    public static void createAssignment(Id speakerId, Id sessionId) {
        if (speakerId == null || sessionId == null) {
        throw new AuraHandledException('Speaker and Session are required.');
    }

    // Get selected session details
    Session__c selectedSession = [
        SELECT Id, Session_Date__c, Start_Time__c, End_Time__c
        FROM Session__c
        WHERE Id = :sessionId
        LIMIT 1
    ];

    // Check overlapping sessions
    Integer overlapCount = [
        SELECT COUNT()
        FROM Speaker_Assignment__c
        WHERE Speaker__c = :speakerId
        AND Session__r.Session_Date__c = :selectedSession.Session_Date__c
        AND (
            (Session__r.Start_Time__c < :selectedSession.End_Time__c)
            AND (Session__r.End_Time__c > :selectedSession.Start_Time__c)
        )
    ];

    if (overlapCount > 0) {
        throw new AuraHandledException(
            'Speaker already booked for an overlapping session.'
        );
    }

    insert new Speaker_Assignment__c(
        Speaker__c = speakerId,
        Session__c = sessionId
    );
}
}