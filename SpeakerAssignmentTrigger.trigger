trigger SpeakerAssignmentTrigger on Speaker_Assignment__c (before insert, before update) {
SpeakerAssignmentHandler.validateOverlap(Trigger.new);
}