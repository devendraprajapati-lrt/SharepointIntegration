public with sharing class SPOneDriveBrowser {
    
    public class OneDriveItem {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String webUrl;
        @AuraEnabled public Boolean isFolder;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<OneDriveItem> getFolderItems(String folderId) {
        
        String accessToken = SPOAuthorization.generateAccessToken();
        
        String endpoint =
            String.isBlank(folderId)
            ? 'https://graph.microsoft.com/v1.0/me/drive/root/children'
            : 'https://graph.microsoft.com/v1.0/me/drive/items/' + folderId + '/children';
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        
        HttpResponse res = new Http().send(req);
        
        if (res.getStatusCode() != 200) {
            throw new AuraHandledException(
                'Graph error: ' + res.getStatusCode() + ' ' + res.getBody()
            );
        }
        
        Map<String, Object> json =
            (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        
        List<Object> values = (List<Object>) json.get('value');
        List<OneDriveItem> results = new List<OneDriveItem>();
        
        for (Object o : values) {
            Map<String, Object> item = (Map<String, Object>) o;
            
            OneDriveItem odi = new OneDriveItem();
            odi.id = (String) item.get('id');
            odi.name = (String) item.get('name');
            odi.webUrl = (String) item.get('webUrl');
            odi.isFolder = item.containsKey('folder');
            
            results.add(odi);
        }
        
        return results;
    }
    
}