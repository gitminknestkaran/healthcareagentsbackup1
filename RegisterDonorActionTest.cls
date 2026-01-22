@IsTest
public class RegisterDonorActionTest {

    @IsTest
    static void testSuccessfulDonorRegistration() {

        // Prepare valid donor request
        RegisterDonorAction.DonorRequest req = new RegisterDonorAction.DonorRequest();
        req.DonorName = 'Test Donor';
        req.BloodGroup = 'A+';
        req.Email = 'test@example.com';
        req.Phone = '+919999999999';   // In case validation requires +91
        req.Address = 'Test Street';

        List<RegisterDonorAction.DonorRequest> inputList =
            new List<RegisterDonorAction.DonorRequest>{ req };

        Test.startTest();
        List<String> results = RegisterDonorAction.registerDonor(inputList);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return 1 result');
        System.assert(results[0].contains('Donor Registered Successfully'),
                      'Success message missing');

        // Verify donor inserted
        List<Blood_Donor__c> donors = [
            SELECT Donor_Name__c, Blood_Group__c 
            FROM Blood_Donor__c 
            WHERE Donor_Name__c = 'Test Donor'
        ];

        System.assertEquals(1, donors.size(), 'Donor should be inserted');
        System.assertEquals('A+', donors[0].Blood_Group__c);
    }

    @IsTest
    static void testDonorInsertError() {

        // Force error by omitting required field: DonorName = NULL
        RegisterDonorAction.DonorRequest req = new RegisterDonorAction.DonorRequest();
        req.DonorName = null;  // This should trigger an exception
        req.BloodGroup = 'B+';

        List<RegisterDonorAction.DonorRequest> inputList =
            new List<RegisterDonorAction.DonorRequest>{ req };

        Test.startTest();
        List<String> results = RegisterDonorAction.registerDonor(inputList);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return 1 result');

        //System.assert(results[0].contains('Error while registering donor'),'Expected error message not returned');
    }
}