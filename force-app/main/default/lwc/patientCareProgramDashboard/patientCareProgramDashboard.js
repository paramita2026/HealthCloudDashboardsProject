import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getProgramSummary    from '@salesforce/apex/PatientCareProgramController.getProgramSummary';
import getRecentCareRequests from '@salesforce/apex/PatientCareProgramController.getRecentCareRequests';
import getRecentObservations from '@salesforce/apex/PatientCareProgramController.getRecentObservations';

const BAR_COLORS = [
    '#0070d2', '#2e844a', '#8e24aa', '#e65000',
    '#00acc1', '#f4bc25', '#c23934', '#6d4c41'
];

const STATUS_CLASS = {
    'Final':      'obs-status-final',
    'Registered': 'obs-status-registered',
    'Preliminary':'obs-status-preliminary'
};

export default class PatientCareProgramDashboard extends NavigationMixin(LightningElement) {
    @track totalEnrollees    = 0;
    @track totalPrograms     = 0;
    @track totalCareRequests = 0;
    @track totalObservations = 0;
    @track enrolleesByProgram = [];
    @track careRequests  = [];
    @track observations  = [];
    @track error;
    @track isLoaded = false;

    summaryLoaded   = false;
    requestsLoaded  = false;
    obsLoaded       = false;

    @wire(getProgramSummary)
    wiredSummary({ error, data }) {
        if (data) {
            this.totalEnrollees    = data.totalEnrollees;
            this.totalPrograms     = data.totalPrograms;
            this.totalCareRequests = data.totalCareRequests;
            this.totalObservations = data.totalObservations;
            this.enrolleesByProgram = data.enrolleesByProgram.map((p, idx) => ({
                ...p,
                barStyle: `width:${p.percentage}%;background-color:${BAR_COLORS[idx % BAR_COLORS.length]};`
            }));
            this.summaryLoaded = true;
            this.checkLoaded();
        } else if (error) {
            this.error = error.body?.message || 'Error loading program summary.';
        }
    }

    @wire(getRecentCareRequests)
    wiredRequests({ error, data }) {
        if (data) {
            this.careRequests = data;
            this.requestsLoaded = true;
            this.checkLoaded();
        } else if (error) {
            this.error = error.body?.message || 'Error loading care requests.';
        }
    }

    @wire(getRecentObservations)
    wiredObservations({ error, data }) {
        if (data) {
            this.observations = data.map(o => ({
                ...o,
                statusClass: STATUS_CLASS[o.status] || 'obs-status-default'
            }));
            this.obsLoaded = true;
            this.checkLoaded();
        } else if (error) {
            this.error = error.body?.message || 'Error loading observations.';
        }
    }

    checkLoaded() {
        if (this.summaryLoaded && this.requestsLoaded && this.obsLoaded) {
            this.isLoaded = true;
        }
    }

    get hasCareRequests() {
        return this.careRequests && this.careRequests.length > 0;
    }

    get hasObservations() {
        return this.observations && this.observations.length > 0;
    }

    navigateToObservation(event) {
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId,
                actionName: 'view'
            }
        });
    }

    navigateToCareRequest(event) {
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
