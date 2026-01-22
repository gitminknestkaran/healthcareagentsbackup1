public with sharing class PatientRecordAgent {

    // Wrapper class for input
    public class PatientInput {
        @InvocableVariable(required=true)
        public String patientName;
    }

    // Wrapper class for output
    public class PatientOutput {
        @InvocableVariable
        public String responseText;
    }

    // Invocable method to fetch patient + doctor name
    @InvocableMethod(label='Fetch Patient Details' description='Returns patient details with assigned doctor')
    public static List<PatientOutput> fetchPatientRecords(List<PatientInput> inputList) {
        List<PatientOutput> results = new List<PatientOutput>();

        for (PatientInput inputVar : inputList) {
            PatientOutput outputVar = new PatientOutput();

            try {
                Patient__c patient = [
                    SELECT Name, Name__c, Date_of_Birth__c, Gender__c, Blood_Group__c,
                           Address__c, Phone__c, Email__c,
                           Doctor__c, Doctor__r.Name
                    FROM Patient__c
                    WHERE Name__c = :inputVar.patientName
                    LIMIT 1
                ];

                outputVar.responseText = 'I found the patient record for ' + patient.Name__c + '. Here are the details:\n\n' +
                    'Patient ID: ' + patient.Name + '\n' +
                    'Name: ' + patient.Name__c + '\n' +
                    'Date of Birth: ' + String.valueOf(patient.Date_of_Birth__c) + '\n' +
                    'Gender: ' + patient.Gender__c + '\n' +
                    'Blood Group: ' + patient.Blood_Group__c + '\n' +
                    'Address: ' + patient.Address__c + '\n' +
                    'Phone: ' + patient.Phone__c + '\n' +
                    'Email: ' + patient.Email__c + '\n' +
                    'Doctor Assigned: ' + (patient.Doctor__c != null ? patient.Doctor__r.Name : 'Not Assigned');

            } catch (Exception e) {
                outputVar.responseText = 'No patient record found for ' + inputVar.patientName;
            }

            results.add(outputVar);
        }

        return results;
    }
}