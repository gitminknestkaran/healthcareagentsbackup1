import { LightningElement, track } from 'lwc';

export default class ClaimsGuide extends LightningElement {

    @track claimType = 'cashless';
    @track steps = [];

    connectedCallback() {
        this.loadSteps();
    }

    /* -------------------------
       Toggle Claim Type
    --------------------------*/
    handleToggle(event) {
        this.claimType = event.currentTarget.dataset.type;
        this.loadSteps();
    }

    /* -------------------------
       Load Steps
    --------------------------*/
    loadSteps() {
        const cashlessSteps = [
            { id: 1, title: 'Choose a Network Hospital', description: 'Select a hospital that is part of the insurer’s network.' },
            { id: 2, title: 'Inform the Insurer / TPA', description: 'Notify your insurer or TPA before or during admission.' },
            { id: 3, title: 'Submit Pre-Authorization Request', description: 'Hospital submits a pre-authorization request with medical details.' },
            { id: 4, title: 'Authorization Review', description: 'Insurer reviews and approves the request.' },
            { id: 5, title: 'Treatment & Monitoring', description: 'Receive treatment as approved.' },
            { id: 6, title: 'Discharge & Settlement', description: 'Insurer settles the bill directly with the hospital.' }
        ];

        const reimbursementSteps = [
            { id: 1, title: 'Hospitalization', description: 'Get treated at any hospital of your choice.' },
            { id: 2, title: 'Pay Hospital Bills', description: 'Settle bills upfront and collect all receipts.' },
            { id: 3, title: 'Collect Documents', description: 'Discharge summary, bills, prescriptions, reports.' },
            { id: 4, title: 'Submit Claim Form', description: 'Submit documents to insurer or TPA.' },
            { id: 5, title: 'Claim Review', description: 'Insurer verifies submitted documents.' },
            { id: 6, title: 'Reimbursement', description: 'Approved amount is credited to your account.' }
        ];

        const source = this.claimType === 'cashless'
            ? cashlessSteps
            : reimbursementSteps;

        this.steps = source.map(step => ({
            ...step,
            open: false,
            icon: '▾'
        }));
    }

    /* -------------------------
       Accordion Toggle
    --------------------------*/
    toggleStep(event) {
        const id = Number(event.currentTarget.dataset.id);

        this.steps = this.steps.map(step => {
            const isOpen = step.id === id ? !step.open : false;
            return {
                ...step,
                open: isOpen,
                icon: isOpen ? '▴' : '▾'
            };
        });
    }

    /* -------------------------
       UI Helpers
    --------------------------*/
    get activeTitle() {
        return this.claimType === 'cashless'
            ? 'Cashless Claim Process'
            : 'Reimbursement Claim Process';
    }

    get cashlessBtnClass() {
        return `toggle-btn ${this.claimType === 'cashless' ? 'active' : ''}`;
    }

    get reimbursementBtnClass() {
        return `toggle-btn ${this.claimType === 'reimbursement' ? 'active' : ''}`;
    }
}