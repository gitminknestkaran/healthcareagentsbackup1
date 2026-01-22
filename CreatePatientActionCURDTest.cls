@IsTest
public class CreatePatientActionCURDTest {

    @IsTest
    static void testCreatePatient() {

        List<CreatePatientActionwithCURDPermission.Input> inputs = 
            new List<CreatePatientActionwithCURDPermission.Input>();

        // 1️⃣ CASE: Agent context = FALSE → Should block creation
        CreatePatientActionwithCURDPermission.Input blocked = 
            new CreatePatientActionwithCURDPermission.Input();
        blocked.canCreatePatient = 'false';
        blocked.patientName = 'Blocked Patient';
        blocked.email = 'blocked@test.com';
        blocked.phone = '+919999999999';
        blocked.bloodGroup = 'O+';
        blocked.dateOfBirth = Date.today().addYears(-20);
        inputs.add(blocked);

        // 2️⃣ CASE: Agent context = TRUE → Should create patient
        CreatePatientActionwithCURDPermission.Input allowed = 
            new CreatePatientActionwithCURDPermission.Input();
        allowed.canCreatePatient = 'true';
        allowed.patientName = 'John Doe';
        allowed.email = 'john@test.com';
        allowed.phone = '+918888888888';
        allowed.bloodGroup = 'A+';
        allowed.dateOfBirth = Date.today().addYears(-25);
        inputs.add(allowed);

        Test.startTest();
        List<CreatePatientActionwithCURDPermission.Output> results =
            CreatePatientActionwithCURDPermission.createPatient(inputs);
        Test.stopTest();

        // Assertions
        System.assertEquals(2, results.size(), 'Two results expected');

        // BLOCKED CASE
        System.assertEquals(null, results[0].patientId);
        System.assert(results[0].message.contains('blocked'), 'Blocked message expected');

        // ALLOWED CASE (Created record)
        System.assertNotEquals(null, results[1].patientId, 'Patient should be created');
        System.assert(results[1].message.contains('Successfully created Patient'));

        // Verify only one patient is inserted
        List<Patient__c> inserted = [SELECT Id FROM Patient__c];
        System.assertEquals(1, inserted.size(), 'Only 1 patient should be inserted');
    }
}