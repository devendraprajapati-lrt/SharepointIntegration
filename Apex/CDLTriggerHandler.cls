public class CDLTriggerHandler {
public static Boolean isRunning = false;
   @AuraEnabled(cacheable=true)
public static String getrecorType(Id oppId) {
    return [
        SELECT RecordType.DeveloperName
        FROM Opportunity
        WHERE Id = :oppId
    ].RecordType.DeveloperName;
}
}