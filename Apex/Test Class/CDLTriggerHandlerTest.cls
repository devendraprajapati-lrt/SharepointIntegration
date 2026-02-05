@IsTest
private class CDLTriggerHandlerTest {

    @IsTest
    static void testGetRecordType() {
        RecordType oppRT = [
            SELECT Id, DeveloperName
            FROM RecordType
            WHERE SObjectType = 'Opportunity'
            LIMIT 1
        ];

        // Step 2: Create test Opportunity
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(10),
            RecordTypeId = oppRT.Id
        );
        insert opp;

        // Step 3: Call the method inside Test context
        Test.startTest();
        String recordTypeName = CDLTriggerHandler.getrecorType(opp.Id);
        Test.stopTest();

        // Step 4: Assert the result
        System.assertEquals(
            oppRT.DeveloperName,
            recordTypeName,
            'Record Type Developer Name should match'
        );
    }
}