public class InsuranceClaimAction {

    // ===== Request Wrapper =====
    public class Request {

        @InvocableVariable(required=true)
        public String claimType; // Cashless / Reimbursement

        @InvocableVariable(required=true)
        public String patientNumber; // P-0003

        @InvocableVariable(required=true)
        public String policyNumber; // PID-0001

        @InvocableVariable(required=true)
        public String hospitalName; // Apollo Hospital

        @InvocableVariable(required=true)
        public String tpa; // MediAssist

        @InvocableVariable
        public Boolean isEmergency;

        @InvocableVariable
        public Datetime admissionDateTime;

        @InvocableVariable
        public Date dischargeDateTime;
    }

    // ===== Response Wrapper =====
    public class Response {

        @InvocableVariable
        public Id insuranceClaimId;

        @InvocableVariable
        public String insuranceClaimNumber;

        @InvocableVariable
        public String nextStepMessage;
    }

    // ===== Invocable Method =====
    @InvocableMethod(
        label='File Insurance Claim (Patient, Policy & Active Check)'
        description='Creates Insurance Claim after validating patient, policy ownership and policy active status'
    )
    public static List<Response> fileClaim(List<Request> requests) {

        List<Response> responses = new List<Response>();
        List<Insurance_Claim__c> claimsToInsert = new List<Insurance_Claim__c>();

        // ----------------------------------------
        // 1️⃣ Collect Keys
        // ----------------------------------------
        Set<String> patientNumbers = new Set<String>();
        Set<String> policyNumbers = new Set<String>();
        Set<String> hospitalNames = new Set<String>();
        Set<String> tpas = new Set<String>();

        for (Request req : requests) {
            patientNumbers.add(req.patientNumber);
            policyNumbers.add(req.policyNumber);
            hospitalNames.add(req.hospitalName);
            tpas.add(req.tpa);
        }

        // ----------------------------------------
        // 2️⃣ Query Patients
        // ----------------------------------------
        Map<String, Patient__c> patientMap = new Map<String, Patient__c>();

        for (Patient__c p : [
            SELECT Id, Name
            FROM Patient__c
            WHERE Name IN :patientNumbers
        ]) {
            patientMap.put(p.Name, p);
        }

        // ----------------------------------------
        // 3️⃣ Query Policies (INCLUDING ACTIVE FLAG)
        // ----------------------------------------
        Map<String, Insurance_Policy__c> policyMap =
            new Map<String, Insurance_Policy__c>();

        for (Insurance_Policy__c pol : [
            SELECT Id, Name, PatientId__c, Is_Policy_Active__c
            FROM Insurance_Policy__c
            WHERE Name IN :policyNumbers
        ]) {
            policyMap.put(pol.Name, pol);
        }

        // ----------------------------------------
        // 4️⃣ Query Hospital Network
        // ----------------------------------------
        Map<String, Hospital_Network_Hospital__c> hospitalMap =
            new Map<String, Hospital_Network_Hospital__c>();

        for (Hospital_Network_Hospital__c hosp : [
            SELECT Id, Name, TPA__c, Is_Network_Hospital_by_TPA__c
            FROM Hospital_Network_Hospital__c
            WHERE Name IN :hospitalNames
              AND TPA__c IN :tpas
        ]) {
            hospitalMap.put(hosp.Name + '|' + hosp.TPA__c, hosp);
        }

        // ----------------------------------------
        // 5️⃣ Create Claims with ALL VALIDATIONS
        // ----------------------------------------
        for (Request req : requests) {

            Patient__c patient = patientMap.get(req.patientNumber);
            Insurance_Policy__c policy = policyMap.get(req.policyNumber);

            // ❌ Patient or Policy not found
            if (patient == null || policy == null) {
                Response err = new Response();
                err.nextStepMessage =
                    'Invalid patient number or policy number. Please verify and try again.';
                responses.add(err);
                continue;
            }

            // ❌ Policy does not belong to patient
            if (policy.PatientId__c != patient.Id) {
                Response err = new Response();
                err.nextStepMessage =
                    'The provided insurance policy does not belong to the specified patient.';
                responses.add(err);
                continue;
            }

            // ❌ Policy is NOT active
            if (!policy.Is_Policy_Active__c) {
                Response err = new Response();
                err.nextStepMessage =
                    'The insurance policy is not active. Claims can only be filed for active policies.';
                responses.add(err);
                continue;
            }

            Hospital_Network_Hospital__c hospital =
                hospitalMap.get(req.hospitalName + '|' + req.tpa);

            Insurance_Claim__c claim = new Insurance_Claim__c();

            // Relationships
            claim.Patient__c = patient.Id;
            claim.Insurance_Policy__c = policy.Id;

            // Claim details
            claim.Claim_Type__c = req.claimType;
            claim.Admission_Date_and_Time__c = req.admissionDateTime;
            claim.Discharge_Date__c = req.dischargeDateTime;
            claim.Is_Emergency__c = req.isEmergency;

            // Hospital logic
            if (hospital != null) {
                claim.Is_Network_Hospital__c =
                    hospital.Is_Network_Hospital_by_TPA__c;
                claim.TPA__c = hospital.TPA__c;
            } else {
                claim.Is_Network_Hospital__c = false;
                claim.TPA__c = req.tpa;
            }

            // Business rules
            claim.Claim_Status__c = 'Initiated';

            if (req.claimType == 'Cashless') {
                if (claim.Is_Network_Hospital__c) {
                    claim.PreAuth_Status__c = 'Approved';
                } else {
                    claim.PreAuth_Status__c = 'Denied';
                    claim.Claim_Status__c = 'Reimbursement Required';
                    claim.Claim_Type__c = 'Reimbursement';
                }
            } else {
                claim.PreAuth_Status__c = 'Approved';
            }

            claimsToInsert.add(claim);
        }

        // ----------------------------------------
        // 6️⃣ Insert Claims & Respond
        // ----------------------------------------
        if (!claimsToInsert.isEmpty()) {
            insert claimsToInsert;

            for (Insurance_Claim__c claim : claimsToInsert) {

                Response res = new Response();
                res.insuranceClaimId = claim.Id;
                res.insuranceClaimNumber = claim.Name;

                if (claim.Claim_Type__c == 'Cashless' &&
                    claim.PreAuth_Status__c == 'Approved') {

                    res.nextStepMessage =
                        'Your cashless claim has been initiated successfully. ' +
                        'Please upload pre-hospitalization documents within 5 days.';
                } else {
                    res.nextStepMessage =
                        'Your reimbursement claim has been created. ' +
                        'Please upload bills and discharge summary within 5 days.';
                }

                responses.add(res);
            }
        }

        return responses;
    }
}