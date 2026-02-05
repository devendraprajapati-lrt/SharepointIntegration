public class OpportunityQueueable implements Queueable, Database.AllowsCallouts {

    private Id oppId;

    public OpportunityQueueable(Id oppId) {
        this.oppId = oppId;
    }

    public void execute(QueueableContext context) {

        Opportunity opp = [
            SELECT Account.Name,
                   AccountId,
                   RecordType.Name
            FROM Opportunity
            WHERE Id = :oppId
            LIMIT 1
        ];

        if (opp.AccountId == null || opp.RecordType == null) {
            return;
        }

        String recordTypeName = opp.RecordType.Name;
        if (
            recordTypeName == 'Default' ||
            recordTypeName == 'Salesforce Inc' ||
            recordTypeName == 'Salesforce India'
        ) {

            String path =
                'Opportunity/Account/SharePoint 2026/' +
                opp.Account.Name;
            
            if (!Test.isRunningTest()) {
                SPCreateFolder.CreateStructure(path);
            }
            return;

        }
        if (recordTypeName == 'Change Order') {
            
            Date today = Date.today();
            Datetime nowDt = Datetime.now();
            
            String monthYear =
                nowDt.format('MMMM') + '\'' +
                String.valueOf(nowDt.year()).right(2);
            
            String finalPath =
                'Salesforce USA/Deals - Closed Won/' +
                opp.Account.Name + '/' +
                recordTypeName + ' - ' + monthYear;
            
			if (!Test.isRunningTest()) {
                SPCreateFolder.createSingleFolder(finalPath);
            }        } 
        else if (recordTypeName == 'Managed Services - MSP') {
            
            date today = Date.today();
            Datetime nowDt = Datetime.now();
            
            String monthYear =
                nowDt.format('MMMM') + '\'' +
                String.valueOf(nowDt.year()).right(2);
            
            String finalPath =
                'Salesforce USA/Deals - Closed Won/' +
                opp.Account.Name + '/' +
                recordTypeName + ' - ' + monthYear;
            if (!Test.isRunningTest()) {
        		SPCreateFolder.createSingleFolder(finalPath);
    }
        }
    }
}