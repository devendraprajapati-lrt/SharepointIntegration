trigger CDLTrigger on ContentDocumentLink (after insert) {

    if (CDLTriggerHandler.isRunning) return;
    CDLTriggerHandler.isRunning = true;

    Map<Id, Id> contentDocToOppMap = new Map<Id, Id>();

    for (ContentDocumentLink cdl : Trigger.new) {
        if (cdl.LinkedEntityId != null &&
            cdl.LinkedEntityId.getSObjectType() == Opportunity.SObjectType) {
            contentDocToOppMap.put(cdl.ContentDocumentId, cdl.LinkedEntityId);
        }
    }

    if(contentDocToOppMap.isEmpty()) return;
	
    List<ContentVersion> cvs = [
        SELECT Id, ContentDocumentId
        FROM ContentVersion
        WHERE ContentDocumentId IN :contentDocToOppMap.keySet()
        AND IsLatest = true
    ];

    Map<Id, Id> cvToOppMap = new Map<Id, Id>();
    for (ContentVersion cv : cvs) {
        cvToOppMap.put(cv.Id, contentDocToOppMap.get(cv.ContentDocumentId));
    }

    if (!cvToOppMap.isEmpty()) {
        System.enqueueJob(new SPNotesQueueable(cvToOppMap));
    }
}