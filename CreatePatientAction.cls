public with sharing class CreatePatientAction {
    // Input structure for the Agent or Flow
    public class Input {
        @InvocableVariable(required=true description='Can the End User Create Patient Record')
        public String canCreatePatient;
        @InvocableVariable(required=true description='Patient Name')
        public String patientName;

        @InvocableVariable(required=true description='Patient Email')
        public String email;

        @InvocableVariable(required=true description='Patient Phone')
        public String phone;

        @InvocableVariable
        public String bloodGroup;

        @InvocableVariable(required=true description='Patient Date of Birth (yyyy-MM-dd)')
        public Date dateOfBirth;
    }

    // Output structure
    public class Output {
        @InvocableVariable(description='Newly Created Patient Id')
        public Id patientId;

        @InvocableVariable(description='Confirmation Message')
        public String message;
    }

    @InvocableMethod(label='Create New Patient Record' description='Creates a new Patient__c record')
    public static List<Output> createPatient(List<Input> requests) {
        List<Output> results = new List<Output>();
        List<Patient__c> patientsToInsert = new List<Patient__c>();
        if (Schema.sObjectType.Patient__c.isCreateable() == False) {
    		throw new SecurityException('You do not have permission to create Patient records.');
        }else{
         for (Input req : requests) {
            Patient__c patient = new Patient__c();
            patient.Name__c = req.patientName;
            patient.Email__c = req.email;
            patient.Phone__c = req.phone;
            patient.Blood_Group__c = req.bloodGroup;
            patient.Date_of_Birth__c = req.dateOfBirth;

            patientsToInsert.add(patient);
        }
        }
        // Insert patients
        insert patientsToInsert;

        // Prepare responses
        for (Patient__c p : patientsToInsert) {
            Output o = new Output();
            o.patientId = p.Id;
            o.message = 'Successfully created new Patient: ' + p.Name__c;
            results.add(o);
        }

        return results;
    }
}