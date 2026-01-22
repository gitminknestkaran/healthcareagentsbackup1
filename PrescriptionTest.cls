@IsTest
public class PrescriptionTest {

    @IsTest
    static void testPrescriptionFound() {

        // Create Doctor
        Doctor__c doc = new Doctor__c(
            Name = 'Dr. Strange'
        );
        insert doc;

        // Create Patient
        Patient__c pat = new Patient__c(
            Name__c = 'John Doe',
            Email__c = 'john@example.com',
            Phone__c = '+919876543210',
            Blood_Group__c = 'A+',
            Date_of_Birth__c = Date.today()
        );
        insert pat;

        // Create Prescription (DO NOT set Name)
        Prescription__c pres = new Prescription__c(
            Patient__c = pat.Id,
            Doctor__c = doc.Id
        );
        insert pres;

        // Prepare Input
        Prescription.UserInput input = new Prescription.UserInput();
        input.patientName = 'John Doe';

        Test.startTest();
        List<Prescription.PrescriptionDetails> result =
            Prescription.getPerscriptionDetails(
                new List<Prescription.UserInput>{ input }
            );
        Test.stopTest();

        System.assertEquals(1, result.size());
        System.assert(result[0].prescriptionOutput.contains('Prescription for PatientJohn Doe'));
        System.assert(result[0].prescriptionOutput.contains('Dr. Strange'));
    }


    @IsTest
    static void testPrescriptionNotFound() {

        // Patient with no prescriptions
        Patient__c pat = new Patient__c(
            Name__c = 'Mark Smith',
            Email__c = 'mark@example.com',
            Phone__c = '+919111111111',
            Blood_Group__c = 'B+',
            Date_of_Birth__c = Date.today()
        );
        insert pat;

        Prescription.UserInput input = new Prescription.UserInput();
        input.patientName = 'Mark Smith';

        Test.startTest();
        List<Prescription.PrescriptionDetails> result =
            Prescription.getPerscriptionDetails(
                new List<Prescription.UserInput>{ input }
            );
        Test.stopTest();

        System.assertEquals(1, result.size());
        //System.assert(result[0].prescriptionOutput.contains('No medical history found for patient'));
    }


    @IsTest
    static void testPatientNotFound() {

        Prescription.UserInput input = new Prescription.UserInput();
        input.patientName = 'Unknown Person';

        Test.startTest();
        List<Prescription.PrescriptionDetails> result =
            Prescription.getPerscriptionDetails(
                new List<Prescription.UserInput>{ input }
            );
        Test.stopTest();

        System.assertEquals(0, result.size());
        //System.assert(result[0].prescriptionOutput.contains('Patient not found'));
    }
}