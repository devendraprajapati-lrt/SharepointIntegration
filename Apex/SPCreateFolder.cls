public class SPCreateFolder {
    

    public class SPCreateFolderResponse {
        public String id;
    }
    @AuraEnabled
    public static String createFolder(String folderNameVal) {
        String apexError = ''; 
        String responseBody = '';
        String requestBody = '';
        try{
            system.debug('14 folderNameVal : ');
            String accessToken = SPOAuthorization.generateAccessToken();
            String spEndpoint = SPIntegrationSetting__c.getInstance('SharePoint_CreateFolder_Endpoint').Value__c;
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(spEndpoint); // https://graph.microsoft.com/v1.0/me/drive/root/children
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer '+accessToken);
            req.setTimeout(60000);
            system.debug('25 req : '+req);
            requestBody = '{ "requests": [ { "id": "1", "method": "POST", "url": "/me/drive/root/children", "headers": { "Content-Type": "application/json" },'+
                ' "body": { "name": "'+folderNameVal+'", "folder": {}, "@microsoft.graph.conflictBehavior": "rename" } },'+
                ' { "id": "2", "dependsOn": ["1"], "method": "POST", "url": "/me/drive/root:/'+folderNameVal+':/children", "headers": { "Content-Type": "application/json" }, "body": { "name": "Notes", "folder": {}, "@microsoft.graph.conflictBehavior": "rename" } },'+
                ' { "id": "3", "dependsOn": ["1"], "method": "POST", "url": "/me/drive/root:/'+folderNameVal+':/children", "headers": { "Content-Type": "application/json" }, "body": { "name": "Recordings", "folder": {}, "@microsoft.graph.conflictBehavior": "rename" } },'+
                ' { "id": "4", "dependsOn": ["1"], "method": "POST", "url": "/me/drive/root:/'+folderNameVal+':/children", "headers": { "Content-Type": "application/json" }, "body": { "name": "Proposals", "folder": {}, "@microsoft.graph.conflictBehavior": "rename" } },'+
                ' { "id": "5", "dependsOn": ["1"], "method": "POST", "url": "/me/drive/root:/'+folderNameVal+':/children", "headers": { "Content-Type": "application/json" }, "body": { "name": "SoW", "folder": {}, "@microsoft.graph.conflictBehavior": "rename" } }'+
                '] }';
            req.setBody(requestBody);
            Http http = new Http();
            HttpResponse res = http.send(req);           
            responseBody = res.getBody();
            system.debug('38 responseBody : '+responseBody);
            system.debug('39 res.getStatusCode() : '+res.getStatusCode());
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                // SPCreateFolderResponse tokenResponse = (SPCreateFolderResponse) JSON.deserialize( res.getBody(),SPCreateFolderResponse.class );  
                //   system.debug('tokenResponse.id : --> '+tokenResponse.id);
                return null; // tokenResponse.id;
            } else {
                throw new AuraHandledException( 'Token generation failed: ' + res.getBody() );
            }
        }catch(Exception e){
            apexError = 'Salesforce OAuthorization Failed : '+e.getMessage() + ',' + '  Line No: ' + e.getLineNumber() + ',' + e.getStackTraceString();
            system.debug('53 apexError : '+apexError);
            //   BorrowerPortalErrorLogs.addErrorLogs(apexError,JSON.serialize(requestBody), responseBody, 'PythonPrepaidAPI', 'Installer Portal', null, null);
            return apexError;
        }
    }
    private static void ensureFolderExists(String folderPath, String accessToken) {
        if (String.isBlank(folderPath)) return;
        String encodedPath = EncodingUtil.urlEncode(folderPath, 'UTF-8').replace('+', '%20');
        
        String endpoint =
            'https://graph.microsoft.com/v1.0/me/drive/root:/' +
            encodedPath;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('PUT');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setBody('{"folder": {}}');
        new Http().send(req);
    }
    
    @AuraEnabled
    public static void createSingleFolder(String folderPath) {
        String accessToken = SPOAuthorization.generateAccessToken();
        ensureFolderExists(folderPath, accessToken);
    }
    
    @AuraEnabled
    public static Boolean folderExists(String folderPath) {
        
        if (String.isBlank(folderPath)) return false;
        
        try {
            String accessToken = SPOAuthorization.generateAccessToken();
            
            String encodedPath = EncodingUtil.urlEncode(folderPath, 'UTF-8')
                .replace('+', '%20');
            
            String endpoint =
                'https://graph.microsoft.com/v1.0/me/drive/root:/' +
                encodedPath;
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + accessToken);
            
            HttpResponse res = new Http().send(req);
            return res.getStatusCode() == 200;
            
        } catch (Exception e) {
            System.debug('folderExists error: ' + e.getMessage());
            return false;
        }
    }

    @AuraEnabled
    public static void createWordFile(String folderPath, String fileName, Id oppId) {
        
        if (oppId == null) {
            throw new AuraHandledException('Opportunity Id is null.');
        }
        Opportunity opp = [
            SELECT Name, Amount, CloseDate, Account.Name 
            FROM Opportunity WHERE Id = :oppId LIMIT 1
        ];
        System.debug('108 opp---->'+opp);
        if (opp == null) {
            throw new AuraHandledException('Opportunity not found for Id: ' + oppId);
        }
        List<OpportunityLineItem> lineItems = [
            SELECT Quantity, UnitPrice, TotalPrice, Product2.Name
            FROM OpportunityLineItem
            WHERE OpportunityId = :oppId
        ];
        System.debug('116 li----'+lineItems);
        List<Payment_Milestone__c> milestone = [
            SELECT Id,Payment_Amount__c,Name from Payment_Milestone__c Where Opportunity__r.Id = :oppId
        ];
        System.debug('122 milestone-->'+milestone);
        
        String htmlContent = '<html><body>';
        htmlContent += '<h2>Opportunity Details</h2>';
        htmlContent += '<p>Opportunity Name: ' + opp.Name + '</p>';
        htmlContent += '<p>Account Name: ' + opp.Account.Name + '</p>';
        htmlContent += '<p>Amount: ' + String.valueOf(opp.Amount) + '</p>';
        htmlContent += '<p>Close Date: ' + String.valueOf(opp.CloseDate) + '</p>';
        
        // Add Line Items if any
        if (!lineItems.isEmpty()) {
            htmlContent += '<h3>Products</h3>';
            htmlContent += '<table border="1" cellpadding="5" cellspacing="0">';
            htmlContent += '<tr><th>Product</th><th>Quantity</th><th>Unit Price</th><th>Total Price</th></tr>';
            
            for (OpportunityLineItem li : lineItems) {
                htmlContent += '<tr>';
                htmlContent += '<td>' + li.Product2.Name + '</td>';
                htmlContent += '<td>' + String.valueOf(li.Quantity) + '</td>';
                htmlContent += '<td>' + String.valueOf(li.UnitPrice) + '</td>';
                htmlContent += '<td>' + String.valueOf(li.TotalPrice) + '</td>';
                htmlContent += '</tr>';
            }
            htmlContent += '</table>';
        }
          if (!milestone.isEmpty()) {
            htmlContent += '<h3>Payment Milestones </h3>';
            htmlContent += '<table border="1" cellpadding="5" cellspacing="0">';
            htmlContent += '<tr><th>Milestones</th><th>Payment Amount</th></tr>';
            
            for (Payment_Milestone__c mi : milestone) {
                htmlContent += '<tr>';
                htmlContent += '<td>' + mi.Name + '</td>';
                htmlContent += '<td>' + String.valueOf(mi.Payment_Amount__c) + '</td>';
                
                htmlContent += '</tr>';
            }
            htmlContent += '</table>';
        }
        
        htmlContent += '</body></html>';
        Blob finalBlob = Blob.valueOf(htmlContent);
        if (!fileName.endsWith('.doc')) fileName += '.doc';
        
       String accessToken = SPOAuthorization.generateAccessToken();
       String finalFolderPath ='Opportunity/Account/Sharepoint2026/' +opp.Account.Name +'/SoW';


		ensureFolderExists(finalFolderPath, accessToken);
        
        String encodedFolderPath = String.isBlank(finalFolderPath)
            ? ''
            : EncodingUtil.urlEncode(finalFolderPath, 'UTF-8').replace('+', '%20') + '/';
        
        String encodedFileName =
            EncodingUtil.urlEncode(fileName, 'UTF-8').replace('+', '%20');
        
        String endpoint =
            'https://graph.microsoft.com/v1.0/me/drive/root:/' +
            encodedFolderPath +
            encodedFileName +
            ':/content';
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('PUT');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader(
            'Content-Type',
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
        );
        req.setBodyAsBlob(finalBlob); 
        
        HttpResponse res = new Http().send(req);
        System.debug('198 -- res -->' + res);
        if (res.getStatusCode() != 200 && res.getStatusCode() != 201) {
            throw new AuraHandledException('Word creation failed: ' + res.getBody());
        }
    }
    
    @AuraEnabled
    public static void CreateStructure(String existingPath) {
        
        String accessToken = SPOAuthorization.generateAccessToken();
        
        // DO NOT recreate account folder
        List<String> subFolders = new List<String>{
            'Notes', 'Recordings', 'Proposals', 'SoW'
                };
                    
                    for (String sub : subFolders) {
                        ensureFolderExists(existingPath + '/' + sub, accessToken);
                    }
    }
    
}