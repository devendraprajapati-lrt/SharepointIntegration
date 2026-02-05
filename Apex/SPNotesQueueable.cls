public class SPNotesQueueable implements Queueable, Database.AllowsCallouts {

    private Map<Id, Id> cvToOppMap;
    private static final String BASE_PATH = 'Opportunity/Account/SharePoint 2026';

    public SPNotesQueueable(Map<Id, Id> cvToOppMap) {
        this.cvToOppMap = cvToOppMap;
    }

    public SPNotesQueueable(Map<Id, Id> cvToOppMap, Integer a) {
        this.cvToOppMap = cvToOppMap;
    }

    public void execute(QueueableContext context) {

        String accessToken;
        accessToken = SPOAuthorization.generateAccessToken();

        List<ContentVersion> cvs = [
            SELECT Id, Title, VersionData
            FROM ContentVersion
            WHERE Id IN :cvToOppMap.keySet()
        ];

        Map<Id, Opportunity> oppMap = new Map<Id, Opportunity>([
            SELECT Id, Account.Name
            FROM Opportunity
            WHERE Id IN :cvToOppMap.values()
        ]);

        for (ContentVersion cv : cvs) {

            Opportunity opp = oppMap.get(cvToOppMap.get(cv.Id));
            if (opp == null || opp.Account == null) continue;

            String accountName = sanitize(opp.Account.Name);
            String folderPath = BASE_PATH + '/' + accountName + '/Notes';
            String fileName = sanitize(cv.Title) + '.doc';

            String fileTitle = cv.Title.escapeHtml4();
            String fileBody = cv.VersionData.toString().escapeHtml4();

            String wordHtml =
                '<html><body>' +
                '<h2>' + fileTitle + '</h2>' +
                '<p>' + fileBody + '</p>' +
                '</body></html>';

            Blob fileBlob = Blob.valueOf(wordHtml);

            uploadFileToExistingFolder(folderPath, fileName, fileBlob, accessToken);
        }
    }

    private void uploadFileToExistingFolder(
        String folderPath,
        String fileName,
        Blob body,
        String accessToken
    ) {
        String fullPath = folderPath + '/' + fileName;
        String encodedPath = EncodingUtil.urlEncode(fullPath, 'UTF-8').replace('+', '%20');

        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://graph.microsoft.com/v1.0/me/drive/root:/' + encodedPath + ':/content');
        req.setMethod('PUT');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader(
            'Content-Type',
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
        );
        req.setBodyAsBlob(body);

        HttpResponse res = new Http().send(req);
        if (res.getStatusCode() != 200 && res.getStatusCode() != 201) {
            throw new CalloutException('Upload failed: ' + res.getBody());
        }
    }

    private String sanitize(String value) {
        return value == null ? '' : value.replaceAll('[\\\\/:*?"<>|]', '_');
    }
}