public with sharing class SPOAuthorization {
    
    public class OAuthTokenResponse {
        public String access_token;
    }
    
    @AuraEnabled
    public static String generateAccessToken() {
        String apexError = ''; 
        String responseBody = '';
        String requestBody = '';
        try{
            
            String spTenantId = SPIntegrationSetting__c.getInstance('SharePoint_Tenant_Id').Value__c;
            String spClientId = SPIntegrationSetting__c.getInstance('SharePoint_Client_Id').Value__c;
            String spClientSecret = SPIntegrationSetting__c.getInstance('SharePoint_Client_Secret').Value__c;
            String spBaseURL = SPIntegrationSetting__c.getInstance('baseURL').Value__c;
            String spOauthEndpoint = SPIntegrationSetting__c.getInstance('SharePoint_Oauth_EndPoint').Value__c;
            String spEndpoint = spBaseURL+spTenantId+spOauthEndpoint; 
            String spRefreshToken = '1.ASoA-2srP5SpOEqkW0tBejAQHLyrSDr0FM1KuDLJLRHkF3gpAZQqAA.BQABAwEAAAADAOz_BQD0_xK1xCzxXYcTHG9zNCEyxRThRsNNDQJnYLUlx4W8Bi2YjY_xqjnMbpg2fiSnzGLOOFSCkSEBPPlGw2L8PfpPf1ROzX0XptsBbcihEEozLt8QQU-9u9hJ7GVURj-LQOAitxQcZ3zLGE3adnTKtdexDpuAeoGDeenm5jG_WF7rvHUrgt4TW35iH4EfF1_R6eu2Rr1Nd3aRNpHdwmiuTweDYrPQg8Ep2vwa6XUne6NZk_vfNvPRs_29JeOxA8I3C78Lutjv4skXRlIIzbtGKBmN68UJ5ObD_n76g_oce7abZ5Xy6VTflRuKF0DDqIK7lekjNgINKYJh9o4gcou1ycy6lnuEJbBcnxScGncZsZZQz2Ki8uARIvlYq3a1Dqi5Vz3gk_q89k3_D1RJ6tNN-c488_PAD1H1uwvkawOoY_j6Gjn8XeLiHB4R2dO5LS9Sy-W7REpHfcFJKeYtreY5f416nLmDI3xOExEPsRlLpmaH5Hz8fcOZxIVDIKHD2MeS8Z_reqzOeq6pdN_HDrbp1DofgJQYflFsB7QmkvI74QLXesVqGtSGulF3hV6N3BRH0vkByG4aZItPqAay_JKnThkK2dsqbx067orKhGALG_qJtgkYbw2AHGZL4Q32gve7CRnKv6K7JNqfStRjfLz4aUPuy6thlriHUSXRGfI_gU5YAICMtlKom7DSfzHkmY_bkRgz5IsgmBIKLvQsAxwQTftWkn1n_RQdAgpwywglrskLDAca4zXUg3-u5WM3Eu-P7grZ6PKJH9M0MPx-5FlGcOdWOe9E6WmSLov7IfHO_MQDjd75JH6SX5jzI0oaFiwvBLDobaaeXl82_KA7meNWgHAMuqDm2zYI6P2D-j5iu30Pww0rhMOk0WYOpFDAyoMjlnk62yvGP7hkOeKROSzXLWFyOQLcG2T1jyNkcJm6h0tixeKMHB_mDHG83xDHrLEO_KuAUoje_Zdu2v-TP7CgHCMxQ8BcmpDrexmHul7g4MtDvgYtv7UROa0RTlBpO-TP956NXcXfT6ApW_yTqvRacHAZc6pqstaY7EwXE2OVvYUBE31MaqxAlTJYQxsF18Dh8gWWgbJrE3N1ka46x3r041yJVZu1y7QE6d55iOcxgw9oeZ2_gcYaboarQvISPUMJq9Zlr84DfHecDsz32-QYRRr1HWkpGgvZHbMu6jhlejLOoS7PRSp4IL6L6KvVis8a1QDGfxO22XOAtM4IckicJ_lGYf-PAVctINrU8mS4keReffGPs2PUarXNJOx3WctwrRnda6e40UXOj9QcFwRgfxYLBzpXYZl__3eXwuH8vSaG-UzOHZFOHjMVHCm_-DB-Z9-PlFkgLfTxj0TirecMYtLPsWfP4QHiFoWQ6dpaj7J69gKQMcDn2hpxkv_3sfFuEZ7UkRoZ';
            String spScope = SPIntegrationSetting__c.getInstance('SharePoint_Scope').Value__c;
            
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(spEndpoint);
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            req.setTimeout(60000);
            
            requestBody = 'grant_type=refresh_token' +
                '&client_id=' + EncodingUtil.urlEncode(spClientId, 'UTF-8') +
                '&client_secret=' + EncodingUtil.urlEncode(spClientSecret, 'UTF-8') +
                '&refresh_token=' + EncodingUtil.urlEncode(spRefreshToken, 'UTF-8')+
                '&scope=' + EncodingUtil.urlEncode(spScope, 'UTF-8') ;
            
            req.setBody(requestBody);
            
            Http http = new Http();
            HttpResponse res = http.send(req);           
            responseBody = res.getBody();
            System.debug('res.getBody() : '+res.getBody());
            if ( res.getStatusCode() == 200 || res.getStatusCode() == 201 ) {
                System.debug('res.getStatusCode() : '+res.getStatusCode());
                OAuthTokenResponse tokenResponse = (OAuthTokenResponse) JSON.deserialize( res.getBody(),OAuthTokenResponse.class );  
                return tokenResponse.access_token;
                
            } else {
                throw new AuraHandledException( 'Token generation failed: ' + res.getBody() );
            }
        }catch(Exception e){
           
            apexError = 'SharePoint OAuthorization Failed : '+e.getMessage() + ',' + '  Line No: ' + e.getLineNumber() + ',' + e.getStackTraceString();
            System.debug('apexError : '+apexError);
           // BorrowerPortalErrorLogs.addErrorLogs(apexError,JSON.serialize(requestBody), responseBody, 'PythonPrepaidAPI', 'Installer Portal', null, null);
            return apexError;
        }
    }
}