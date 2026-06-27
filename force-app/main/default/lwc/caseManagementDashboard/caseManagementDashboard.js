import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getCaseSummary from '@salesforce/apex/CaseDashboardController.getCaseSummary';
import getEscalatedCases from '@salesforce/apex/CaseDashboardController.getEscalatedCases';

const STATUS_COLORS = {
    'New':             '#0070d2',
    'Escalated':       '#e53935',
    'Decision':        '#fb8c00',
    'Nurse Review':    '#43a047',
    'Clinical Review': '#8e24aa',
    'MD Review':       '#00acc1',
    'Admin review':    '#6d4c41',
    'Closed':          '#546e7a'
};

const PRIORITY_CSS = {
    'High':   'badge-high',
    'Medium': 'badge-medium',
    'Low':    'badge-low'
};

export default class CaseManagementDashboard extends NavigationMixin(LightningElement) {
    @track totalCases = 0;
    @track openCases = 0;
    @track escalatedCases = 0;
    @track closedCases = 0;
    @track statusData = [];
    @track escalatedCasesList = [];
    @track error;
    @track isLoaded = false;

    summaryLoaded = false;
    escalatedLoaded = false;

    @wire(getCaseSummary)
    wiredSummary({ error, data }) {
        if (data) {
            this.totalCases     = data.totalCases;
            this.openCases      = data.openCases;
            this.escalatedCases = data.escalatedCases;
            this.closedCases    = data.closedCases;
            this.statusData     = data.statusData.map(s => ({
                status:   s.status,
                count:    s.count,
                barStyle: `width:${s.percentage}%;background-color:${STATUS_COLORS[s.status] || '#747474'};`
            }));
            this.summaryLoaded = true;
            this.checkLoaded();
        } else if (error) {
            this.error = error.body?.message || 'Error loading case summary.';
        }
    }

    @wire(getEscalatedCases)
    wiredEscalated({ error, data }) {
        if (data) {
            this.escalatedCasesList = data.map(c => ({
                ...c,
                ownerName:    c.Owner?.Name ?? '—',
                priorityClass: PRIORITY_CSS[c.Priority] || 'badge-low'
            }));
            this.escalatedLoaded = true;
            this.checkLoaded();
        } else if (error) {
            this.error = error.body?.message || 'Error loading escalated cases.';
        }
    }

    checkLoaded() {
        if (this.summaryLoaded && this.escalatedLoaded) {
            this.isLoaded = true;
        }
    }

    get hasEscalatedCases() {
        return this.escalatedCasesList && this.escalatedCasesList.length > 0;
    }

    navigateToCase(event) {
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId,
                actionName: 'view'
            }
        });
    }
}
