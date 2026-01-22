@IsTest
public class CheckInsuranceAcceptanceActionTest {

    @IsTest
    static void testInsuranceAcceptance() {

        // Create provider that IS accepted
        Insurance_Provider__c acceptedProv = new Insurance_Provider__c(
            Name__c = 'HealthCare Plus',
            Accepted_By_Hospital__c = true
        );
        insert acceptedProv;

        // Create provider that is NOT accepted
        Insurance_Provider__c rejectedProv = new Insurance_Provider__c(
            Name__c = 'Reject Insurance',
            Accepted_By_Hospital__c = false
        );
        insert rejectedProv;

        // Prepare Inputs
        List<CheckInsuranceAcceptanceAction.Request> requests = new List<CheckInsuranceAcceptanceAction.Request>();

        // Case 1 → Accepted TRUE
        CheckInsuranceAcceptanceAction.Request req1 = new CheckInsuranceAcceptanceAction.Request();
        req1.providerName = 'health'; // partial match
        requests.add(req1);

        // Case 2 → Accepted FALSE
        CheckInsuranceAcceptanceAction.Request req2 = new CheckInsuranceAcceptanceAction.Request();
        req2.providerName = 'reject'; // partial match
        requests.add(req2);

        // Case 3 → No match found
        CheckInsuranceAcceptanceAction.Request req3 = new CheckInsuranceAcceptanceAction.Request();
        req3.providerName = 'unknown provider';
        requests.add(req3);

        // Execute method
        Test.startTest();
        List<CheckInsuranceAcceptanceAction.Response> results =
            CheckInsuranceAcceptanceAction.check(requests);
        Test.stopTest();

        System.assertEquals(3, results.size(), '3 responses expected');

        // Case 1: Accepted provider
        System.assertEquals(true, results[0].accepted);
        System.assert(results[0].message.contains('Yes, we accept insurance from'));

        // Case 2: Rejected provider
        System.assertEquals(false, results[1].accepted);
        System.assert(results[1].message.contains('No, we do not accept insurance from'));

        // Case 3: Not found
        System.assertEquals(false, results[2].accepted);
        System.assert(results[2].message.contains('No, we do not accept insurance from unknown provider'));
    }
}