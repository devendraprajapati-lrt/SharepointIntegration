import { LightningElement, track, wire } from 'lwc';
import createFolderApex from '@salesforce/apex/SPCreateFolder.createFolder';
import createWordFile from '@salesforce/apex/SPCreateFolder.createWordFile';
import getFolderItems from '@salesforce/apex/SPOneDriveBrowser.getFolderItems';
import getRecordType from '@salesforce/apex/CDLTriggerHandler.getrecorType';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CurrentPageReference } from 'lightning/navigation';

export default class OneDriveManager extends LightningElement {

    opportunityId;
    folderName = '';
    wordFileName = '';
    folderId = null;

    recordTypeValue = '';

    @track items = [];
    @track breadcrumbSegments = [];

    folderStack = [];

    // Lifecycle
    connectedCallback() {
        this.folderStack = [];
        this.folderId = null;
    }

    // Page Reference (Record Id)
    @wire(CurrentPageReference)
    currentPageReference(pageRef) {
        if (pageRef?.attributes?.recordId) {
            this.opportunityId = pageRef.attributes.recordId;
        }
    }

    // Get Opportunity Record Type
    @wire(getRecordType, { oppId: '$opportunityId' })
    wiredRecordType({ data, error }) {
        if (data) {
            this.recordTypeValue = data;
            console.log('Opportunity Record Type:', this.recordTypeValue);
            this.loadItems();
        } else if (error) {
            console.error('Error fetching Record Type', error);
        }
    }

    // Input handlers
    handleFolderNameChange(e) {
        this.folderName = e.target.value;
    }

    handleWordNameChange(e) {
        this.wordFileName = e.target.value;
    }

    // Create Folder
    createFolder() {
        if (!this.folderName) {
            this.showToast('Error', 'Folder name required', 'error');
            return;
        }

        createFolderApex({
            folderNameVal: this.folderName,
            folderPath: this.getCurrentPath()
        })
            .then(() => {
                this.folderName = '';
                this.loadItems();
                this.showToast('Success', 'Folder created', 'success');
            })
            .catch(e => this.showToast('Error', this.getError(e), 'error'));
    }

    // Create Word File
    createWord() {
        if (!this.wordFileName) {
            this.showToast('Error', 'Word file name required', 'error');
            return;
        }

        createWordFile({
            folderPath: this.getCurrentPath(),
            fileName: this.wordFileName,
            oppId: this.opportunityId
        })
            .then(() => {
                this.wordFileName = '';
                this.loadItems();
                this.showToast('Success', 'Word file created', 'success');
            })
            .catch(e => this.showToast('Error', this.getError(e), 'error'));
    }

    // Load Folder Items
    loadItems() {
        if (!this.recordTypeValue) return;

        getFolderItems({ folderId: this.folderId })
            .then(data => {

                if (
                    !this.folderId &&
                    (
                        this.recordTypeValue === 'Default' ||
                        this.recordTypeValue === 'Salesforce_Inc' ||
                        this.recordTypeValue === 'Salesforce_India'
                    )
                ) {
                    data = data.filter(i => i.name === 'Opportunity');

                } else if (
                    !this.folderId &&
                    (
                        this.recordTypeValue === 'Change_Order' ||
                        this.recordTypeValue === 'Managed_Services_MSP'
                    )
                ) {
                    data = data.filter(i => i.name === 'Salesforce USA');
                }

                this.items = data.map(i => ({
                    ...i,
                    icon: i.isFolder ? 'utility:open_folder' : 'doctype:word'
                }));

                this.updateBreadcrumb();
            })
            .catch(e => this.showToast('Error', this.getError(e), 'error'));
    }

    // Folder Navigation
  openFolder(e) {
    const id = e.currentTarget.dataset.id;
    const name = e.currentTarget.dataset.name;

    const rootName =
        (this.recordTypeValue === 'Change_Order' || this.recordTypeValue === 'Managed_Services_MSP')
            ? 'Salesforce USA'
            : 'Opportunity';

    if (name !== rootName) {
        this.folderStack.push({ id, name });
    }

    this.folderId = id;
    this.loadItems();
}

   handleBreadcrumbClick(e) {
    const pathIndex = parseInt(e.currentTarget.dataset.index, 10);

    // ROOT CLICK → reset everything
    if (pathIndex === 0) {
        this.folderId = null;
        this.folderStack = [];
        this.loadItems();
        return;
    }

    // Normal breadcrumb navigation
    const target = this.folderStack[pathIndex - 1];
    this.folderId = target.id;
    this.folderStack = this.folderStack.slice(0, pathIndex);

    this.loadItems();
}

  updateBreadcrumb() {
    let rootName =
        (this.recordTypeValue === 'Change_Order' || this.recordTypeValue === 'Managed_Services_MSP')
            ? 'Salesforce USA'
            : 'Opportunity';

    const segments = [{
        name: rootName,
        key: 'root',
        index: 0,
        showSeparator: this.folderStack.length > 0
    }];

    this.folderStack.forEach((f, i) => {
        segments.push({
            name: f.name,
            key: f.id,
            index: i + 1,
            showSeparator: i < this.folderStack.length - 1
        });
    });

    this.breadcrumbSegments = segments;
}


    // Helpers
   getCurrentPath() {
    let rootName = '';
    if (this.recordTypeValue === 'Default' || this.recordTypeValue === 'Salesforce_Inc' || this.recordTypeValue === 'Salesforce_India') {
        rootName = 'Opportunity';
    } else if (this.recordTypeValue === 'Change_Order' || this.recordTypeValue === 'Managed_Services_MSP') {
        rootName = 'Salesforce USA';
    }

    const fullPath = [rootName, ...this.folderStack.map(f => f.name)].join('/');
    return fullPath;
}
}