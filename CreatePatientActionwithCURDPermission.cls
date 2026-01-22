public class CreatePatientActionwithCURDPermission {
public class Input {
        @InvocableVariable(required=true description='Can the End User Create Patient Record')
        public String canCreatePatient;

        @InvocableVariable(required=true description='Patient Name for Creating new Record')
        public String patientName;

        @InvocableVariable(required=true description='Patient email for Creating new Record')
        public String email;

        @InvocableVariable(required=true description='Patient phone for Creating new Record')
        public String phone;

        @InvocableVariable(description='Patient bloodGroup for Creating new Record')
        public String bloodGroup;

        @InvocableVariable(required=true description='Can the End User Create Patient Record')
        public Date dateOfBirth;
    }

    public class Output {
        @InvocableVariable(description='Newly Created Patient Id')
        public Id patientId;

        @InvocableVariable(description='Confirmation Message')
        public String message;
    }

    @InvocableMethod(label='Create Patient with CURD Permission' description='Creates Patient only if agent context allows')
    public static List<Output> createPatient(List<Input> requests) {
        List<Output> results = new List<Output>();
        List<Patient__c> patientsToInsert = new List<Patient__c>();

        for (Input req : requests) {

            // ---- Convert agent variable (String → Boolean) ----
            Boolean canCreateFlag = req.canCreatePatient != null &&
                                    req.canCreatePatient.trim().toLowerCase() == 'true';

            // ---- 1: AGENT CONTEXT SAYS NO ----
            if (!canCreateFlag) {
                Output o = new Output();
                o.patientId = null;
                o.message = 'Patient creation blocked: Agent context variable was FALSE.';
                results.add(o);
                continue;
            }

            // ---- 3: BOTH conditions TRUE → Create record ----
            Patient__c p = new Patient__c();
            p.Name__c = req.patientName;
            p.Email__c = req.email;
            p.Phone__c = req.phone;
            p.Blood_Group__c = req.bloodGroup;
            p.Date_of_Birth__c = req.dateOfBirth;

            patientsToInsert.add(p);
        }

        // Insert only the allowed records
        if (!patientsToInsert.isEmpty()) {
            insert patientsToInsert;
        }

        // Build output for inserted records
        for (Patient__c p : patientsToInsert) {
            Output o = new Output();
            o.patientId = p.Id;
            o.message = 'Successfully created Patient: ' + p.Name__c;
            results.add(o);
        }

        return results;
    }
}