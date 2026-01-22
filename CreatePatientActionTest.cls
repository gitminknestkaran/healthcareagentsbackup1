@IsTest
public class CreatePatientActionTest {

    // 1️⃣ SUCCESS CASE: Patient is created
    @IsTest
    static void testCreatePatientSuccess() {

        CreatePatientAction.Input input = new CreatePatientAction.Input();
        input.canCreatePatient = 'true';
        input.patientName = 'John Doe';
        input.email = 'john@example.com';
        input.phone = '+919999999999';
        input.bloodGroup = 'A+';
        input.dateOfBirth = Date.today().addYears(-25);

        List<CreatePatientAction.Input> inputs =
            new List<CreatePatientAction.Input>{ input };

        Test.startTest();
        List<CreatePatientAction.Output> results =
            CreatePatientAction.createPatient(inputs);
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertNotEquals(null, results[0].patientId);
        System.assert(results[0].message.contains('Successfully created'));
    }


    // 2️⃣ EDGE CASE: Empty Request List → covers missing path
    @IsTest
    static void testEmptyInputList() {

        List<CreatePatientAction.Input> emptyList = new List<CreatePatientAction.Input>();

        Test.startTest();
        List<CreatePatientAction.Output> results =
            CreatePatientAction.createPatient(emptyList);
        Test.stopTest();

        // Should return empty list
        System.assertEquals(0, results.size());
    }
}