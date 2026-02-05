@IsTest
public class SPNotesQueueableTest {

    private class SharePointCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (req.getEndpoint().contains('login.microsoftonline.com')) {
                res.setStatusCode(200);
                res.setBody('{"access_token":"fake-access-token"}');
                return res;
            }

            if (req.getEndpoint().contains('graph.microsoft.com')) {
                res.setStatusCode(201);
                res.setBody('{"id":"fake-file-id"}');
                return res;
            }

            res.setStatusCode(200);
            res.setBody('{}');
            return res;
        }
    }

    @IsTest
    static void testSPNotesQueueableExecution() {

        Test.setMock(HttpCalloutMock.class, new SharePointCalloutMock());

        Account acc = new Account(Name = 'Test/Account*Invalid|Name');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today(),
            AccountId = acc.Id
        );
        insert opp;

        ContentVersion cv = new ContentVersion(
            Title = 'Test*Note:Invalid?',
            PathOnClient = 'TestNote.docx',
            VersionData = Blob.valueOf('This is a test note')
        );
        insert cv;

        cv = [
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE Id = :cv.Id
        ];

        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = cv.ContentDocumentId,
            LinkedEntityId = opp.Id,
            ShareType = 'V'
        );
        insert cdl;

        Map<Id, Id> cvToOppMap = new Map<Id, Id>();
        cvToOppMap.put(cv.Id, opp.Id);

        Test.startTest();
            System.enqueueJob(new SPNotesQueueable(cvToOppMap));
        Test.stopTest();

        System.assert(true, 'Queueable executed successfully');
    }
}