@IsTest
public class SPOAuthorizationTest {

    class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"access_token":"success_token"}');
            return res;
        }
    }

    class FailureMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('{"error":"invalid_client"}');
            return res;
        }
    }

    class ExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            throw new CalloutException('Forced exception');
        }
    }

    @TestSetup
    static void setupData() {
        insert new SPIntegrationSetting__c(Name='SharePoint_Tenant_Id', Value__c='test');
        insert new SPIntegrationSetting__c(Name='SharePoint_Client_Id', Value__c='test');
        insert new SPIntegrationSetting__c(Name='SharePoint_Client_Secret', Value__c='test');
        insert new SPIntegrationSetting__c(Name='baseURL', Value__c='https://login.microsoftonline.com/');
        insert new SPIntegrationSetting__c(Name='SharePoint_Oauth_EndPoint', Value__c='/oauth2/v2.0/token');
        insert new SPIntegrationSetting__c(Name='SharePoint_Scope', Value__c='scope');
    }

    @IsTest
    static void testSuccess() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        String token = SPOAuthorization.generateAccessToken();
        Test.stopTest();

        System.assertEquals('success_token', token);
    }

    @IsTest
    static void testElseBlock() {
        Test.setMock(HttpCalloutMock.class, new FailureMock());

        Test.startTest();
        String result = SPOAuthorization.generateAccessToken();
        Test.stopTest();

        System.assert(
            result.contains('SharePoint OAuthorization Failed'),
            'Else block should return authorization failure message'
        );
    }

    @IsTest
    static void testCatchBlock() {
        Test.setMock(HttpCalloutMock.class, new ExceptionMock());

        Test.startTest();
        String result = SPOAuthorization.generateAccessToken();
        Test.stopTest();

        System.assert(
            result.contains('SharePoint OAuthorization Failed'),
            'Catch block should return authorization failure message'
        );
    }
}