@IsTest
public class PatientActionHandlerTest {

    @IsTest
    static void testPatientFound() {

        // Create a patient record that matches the search
        Patient__c p = new Patient__c(
            Name__c = 'John Doe',
            Email__c = 'john@example.com',
            Blood_Group__c = 'A+',
            Phone__c = '+919876543210',   // ✅ FIXED: Valid phone format
            Date_of_Birth__c = Date.newInstance(1995, 1, 10)
        );
        insert p;

        // Prepare request
        PatientActionHandler.Request req = new PatientActionHandler.Request();
        req.patientName = 'John';
        req.email = 'john@example.com';

        Test.startTest();
        List<PatientActionHandler.Response> result =
            PatientActionHandler.execute(new List<PatientActionHandler.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, result.size(), 'Should return one response');

        PatientActionHandler.Response r = result[0];

        System.assertEquals(true, r.found);
        System.assertEquals(p.Id, r.patientId);
        System.assertEquals('John', r.patientName);
        System.assertEquals('john@example.com', r.email);
        System.assertEquals('A+', r.bloodGroup);
        System.assertEquals('+919876543210', r.phone);
        System.assert(r.message.contains('Found existing'));
    }



    @IsTest
    static void testPatientNotFound() {

        // Prepare request for a non-existing patient
        PatientActionHandler.Request req = new PatientActionHandler.Request();
        req.patientName = 'Unknown Person';
        req.email = 'unknown@example.com';

        Test.startTest();
        List<PatientActionHandler.Response> result =
            PatientActionHandler.execute(new List<PatientActionHandler.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, result.size());
        
        PatientActionHandler.Response r = result[0];

        System.assertEquals(false, r.found);
        System.assertEquals(null, r.patientId);
        System.assert(r.message.contains('No Patient found.'));
    }
}