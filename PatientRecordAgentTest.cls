@IsTest
public class PatientRecordAgentTest {

    @IsTest
    static void testPatientFound() {

        // Create a test Doctor (lookup for Patient)
        Doctor__c doc = new Doctor__c(
            Name = 'Dr. Strange'
        );
        insert doc;

        // Create a test Patient
        Patient__c p = new Patient__c(
            Name__c = 'John Doe',
            Date_of_Birth__c = Date.newInstance(1990, 5, 10),
            Gender__c = 'Male',
            Blood_Group__c = 'A+',
            Address__c = 'Test Street',
            Phone__c = '+919999999999',    // VALID PHONE FORMAT 👍
            Email__c = 'john@test.com',
            Doctor__c = doc.Id
        );
        insert p;

        // Prepare input wrapper
        PatientRecordAgent.PatientInput input = new PatientRecordAgent.PatientInput();
        input.patientName = 'John Doe';

        Test.startTest();
        List<PatientRecordAgent.PatientOutput> result =
            PatientRecordAgent.fetchPatientRecords(
                new List<PatientRecordAgent.PatientInput>{ input }
            );
        Test.stopTest();

        System.assertEquals(1, result.size());
        System.assert(result[0].responseText.contains('I found the patient record'));
        System.assert(result[0].responseText.contains('John Doe'));
        System.assert(result[0].responseText.contains('Dr. Strange'));
    }



    @IsTest
    static void testPatientNotFound() {

        // Prepare input for a NON-EXISTING patient
        PatientRecordAgent.PatientInput input = new PatientRecordAgent.PatientInput();
        input.patientName = 'Unknown Person';

        Test.startTest();
        List<PatientRecordAgent.PatientOutput> result =
            PatientRecordAgent.fetchPatientRecords(
                new List<PatientRecordAgent.PatientInput>{ input }
            );
        Test.stopTest();

        System.assertEquals(1, result.size());
        System.assert(result[0].responseText.contains('No patient record found'));
    }
}