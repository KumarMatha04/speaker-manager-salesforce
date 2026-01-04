public class SpeakerAssignmentHandler {
    public static void validateOverlap(List<Speaker_Assignment__c> newList) {
        Set<Id> speakerIds = new Set<Id>();
        Set<Id> sessionIds = new Set<Id>();

        for (Speaker_Assignment__c sa : newList) {
            speakerIds.add(sa.Speaker__c);
            sessionIds.add(sa.Session__c);
        }

        Map<Id, Session__c> sessionMap = new Map<Id, Session__c>(
            [SELECT Id, Session_Date__c, Start_Time__c, End_Time__c
             FROM Session__c WHERE Id IN :sessionIds]
        );

        List<Speaker_Assignment__c> existing =
            [SELECT Id, Speaker__c,
                    Session__r.Session_Date__c,
                    Session__r.Start_Time__c,
                    Session__r.End_Time__c
             FROM Speaker_Assignment__c
             WHERE Speaker__c IN :speakerIds];

        for (Speaker_Assignment__c sa : newList) {
            Session__c newSession = sessionMap.get(sa.Session__c);

            for (Speaker_Assignment__c ex : existing) {
                if (sa.Speaker__c == ex.Speaker__c &&
                    newSession.Session_Date__c == ex.Session__r.Session_Date__c &&
                    newSession.Start_Time__c < ex.Session__r.End_Time__c &&
                    newSession.End_Time__c > ex.Session__r.Start_Time__c) {

                    sa.addError('Speaker is already booked for this time.');
                }
            }
        }
    }
}