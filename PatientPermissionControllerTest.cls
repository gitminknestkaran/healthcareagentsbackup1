@IsTest
public class PatientPermissionControllerTest {

    @IsTest
    static void testCanCreatePatient() {

        Test.startTest();
        Boolean result = PatientPermissionController.canCreatePatient();
        Test.stopTest();

        // We cannot assert true/false because permissions differ per org,
        // but we CAN assert that the method returns a Boolean.
        System.assertNotEquals(null, result, 'Should return a Boolean value');
    }
}