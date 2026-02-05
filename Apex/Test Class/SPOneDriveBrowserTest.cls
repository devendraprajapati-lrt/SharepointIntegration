@IsTest
private class SPOneDriveBrowserTest {
    private class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody(
                '{ "value": [ { "id": "1", "name": "TestFolder", "webUrl": "http://test", "folder": {} } ] }'
            );
            return res;
        }
    }

    private class ErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Server Error');
            return res;
        }
    }

    @IsTest
    static void testGetFolderItemsSuccess() {

        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        List<SPOneDriveBrowser.OneDriveItem> rootItems =
            SPOneDriveBrowser.getFolderItems(null);

        List<SPOneDriveBrowser.OneDriveItem> childItems =
            SPOneDriveBrowser.getFolderItems('folder123');
        Test.stopTest();

        System.assertEquals(1, rootItems.size(), 'Root should return 1 item');
        System.assertEquals('TestFolder', rootItems[0].name);
        System.assertEquals(true, rootItems[0].isFolder);
        System.assertEquals('http://test', rootItems[0].webUrl);

        System.assertEquals(1, childItems.size(), 'Child folder should return 1 item');
    }

    @IsTest
    static void testGetFolderItemsErrorCoverage() {

        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Boolean exceptionThrown = false;

        Test.startTest();
        try {
            SPOneDriveBrowser.getFolderItems(null);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assertEquals(true, exceptionThrown, 'Exception should be thrown for non-200 response');
    }
}