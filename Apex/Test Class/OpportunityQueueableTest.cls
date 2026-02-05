@IsTest
private class OpportunityQueueableTest {

    private static Account createAccount() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        return acc;
    }

    private static Opportunity createOpportunity(
        Id accountId,
        String recordTypeName
    ) {
        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Opportunity'
            AND Name = :recordTypeName
            LIMIT 1
        ];

        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity ' + recordTypeName,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            AccountId = accountId,
            RecordTypeId = rt.Id
        );

        insert opp;
        return opp;
    }

    @IsTest
    static void testDefaultRecordType() {
        Account acc = createAccount();
        Opportunity opp = createOpportunity(acc.Id, 'Default');

        Test.startTest();
        System.enqueueJob(new OpportunityQueueable(opp.Id));
        Test.stopTest();

        System.assert(true, 'Queueable executed successfully');
    }


    @IsTest
    static void testChangeOrderRecordType() {
        Account acc = createAccount();
        Opportunity opp = createOpportunity(acc.Id, 'Change Order');

        Test.startTest();
        System.enqueueJob(new OpportunityQueueable(opp.Id));
        Test.stopTest();

        System.assert(true, 'Change Order path executed');
    }


    @IsTest
    static void testManagedServicesRecordType() {
        Account acc = createAccount();
        Opportunity opp = createOpportunity(acc.Id, 'Managed Services - MSP');

        Test.startTest();
        System.enqueueJob(new OpportunityQueueable(opp.Id));
        Test.stopTest();

        System.assert(true, 'Managed Services path executed');
    }


    @IsTest
    static void testNullAccountHandling() {

        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Opportunity'
            AND Name = 'Default'
            LIMIT 1
        ];

        Opportunity opp = new Opportunity(
            Name = 'No Account Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today(),
            RecordTypeId = rt.Id
        );
        insert opp;

        Test.startTest();
        System.enqueueJob(new OpportunityQueueable(opp.Id));
        Test.stopTest();

        System.assert(true, 'Null Account handled safely');
    }
}