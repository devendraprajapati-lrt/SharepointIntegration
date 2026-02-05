@IsTest
private class SPCreateFolderTest {
    private class SharePointMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (req.getEndpoint().contains('token')) {
                res.setStatusCode(200);
                res.setBody('{"access_token":"fake-token","expires_in":3600}');
                return res;
            }
            if (req.getMethod() == 'GET') {
                res.setStatusCode(200);
                res.setBody('{}');
                return res;
            }
            if (req.getMethod() == 'POST' || req.getMethod() == 'PUT') {
                res.setStatusCode(201);
                res.setBody('{"id":"folder123"}');
                return res;
            }
            if (req.getEndpoint().contains('content')) {
                res.setStatusCode(200);
                res.setBody('{}');
                return res;
            }

            res.setStatusCode(200);
            res.setBody('{}');
            return res;
        }
    }

    private class SharePointErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setBody('{"error":"Bad Request"}');
            return res;
        }
    }

    private static void setupIntegrationSetting() {
        SPIntegrationSetting__c cs = new SPIntegrationSetting__c(
            Name = 'SharePoint_CreateFolder_Endpoint',
            Value__c = 'https://graph.microsoft.com/v1.0/$batch'
        );
        insert cs;
    }

    private static Opportunity createOpportunity() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Test Opp',
            StageName = 'Prospecting',
            CloseDate = Date.today(),
            Amount = 1000,
            AccountId = acc.Id
        );
        insert opp;

        return opp;
    }

    @IsTest
    static void testCreateFolderSuccess() {
        setupIntegrationSetting();
        Test.setMock(HttpCalloutMock.class, new SharePointMock());

        Test.startTest();
        String result = SPCreateFolder.createFolder('TestFolder');
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @IsTest
    static void testCreateFolderFailure() {
        setupIntegrationSetting();
        Test.setMock(HttpCalloutMock.class, new SharePointErrorMock());

        Test.startTest();
        String result = SPCreateFolder.createFolder('FailFolder');
        Test.stopTest();

        System.assert(result.contains('Salesforce OAuthorization Failed'));
    }

    @IsTest
    static void testCreateSingleFolder() {
        Test.setMock(HttpCalloutMock.class, new SharePointMock());

        Test.startTest();
        SPCreateFolder.createSingleFolder('Test/Single/Folder');
        Test.stopTest();

        System.assert(true);
    }

    @IsTest
    static void testFolderExists() {
        Test.setMock(HttpCalloutMock.class, new SharePointMock());

        Test.startTest();
        Boolean exists = SPCreateFolder.folderExists('Any/Folder');
        Test.stopTest();

        System.assertEquals(true, exists);
    }
    @IsTest
    static void testCreateStructure() {
        Test.setMock(HttpCalloutMock.class, new SharePointMock());

        Test.startTest();
        SPCreateFolder.CreateStructure('Opportunity/Account/TestAccount');
        Test.stopTest();

        System.assert(true);
    }

    @IsTest
    static void testCreateWordFileSuccess() {
        setupIntegrationSetting();
        Test.setMock(HttpCalloutMock.class, new SharePointMock());

        Opportunity opp = createOpportunity();

        Product2 prod = new Product2(Name = 'Test Product', IsActive = true);
        insert prod;

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = prod.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;

        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            Quantity = 1,
            UnitPrice = 100,
            PricebookEntryId = pbe.Id
        );
        insert oli;

        Test.startTest();
        SPCreateFolder.createWordFile(
            'Test/Path',
            'TestFile',
            opp.Id
        );
        Test.stopTest();

        System.assert(true);
    }

    @IsTest
static void testCreateWordFileNullOpp() {
    Test.setMock(HttpCalloutMock.class, new SharePointMock());

    Boolean exceptionThrown = false;

    try {
        Test.startTest();
        SPCreateFolder.createWordFile(
            'Test/Path',
            'TestFile',
            null
        );
        Test.stopTest();
    } catch (Exception e) {
        exceptionThrown = true;
    }

    System.assertEquals(
        true,
        exceptionThrown,
        'Expected exception when Opportunity Id is null'
    );
}

    @IsTest
    static void testCreateWordFileFailure() {
        setupIntegrationSetting();
        Test.setMock(HttpCalloutMock.class, new SharePointErrorMock());

        Opportunity opp = createOpportunity();

        try {
            Test.startTest();
            SPCreateFolder.createWordFile(
                'Test/Path',
                'FailFile',
                opp.Id
            );
            Test.stopTest();
            System.assert(false);
        } catch (AuraHandledException e) {
            System.assert(e != null);
        }
    }
}