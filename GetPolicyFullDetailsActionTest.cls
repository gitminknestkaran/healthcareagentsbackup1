@IsTest
public class GetPolicyFullDetailsActionTest {

    // 1️⃣ Patient NOT FOUND test
    @IsTest
    static void testPatientNotFound() {

        GetPolicyFullDetailsAction.Request req =
            new GetPolicyFullDetailsAction.Request();
        req.patientNumber = 'P-000999';  // Not existing

        Test.startTest();
        List<GetPolicyFullDetailsAction.Response> res =
            GetPolicyFullDetailsAction.getPolicyDetails(
                new List<GetPolicyFullDetailsAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('No patient found'));
    }


    // 2️⃣ Patient found but NO POLICY test
    @IsTest
    static void testNoPolicyFound() {

        // Insert patient
        Patient__c p = new Patient__c(Name__c = 'Patient Without Policy');
        insert p;

        // Get AutoNumber Name (P-xxxx)
        p = [SELECT Name FROM Patient__c WHERE Id = :p.Id];

        GetPolicyFullDetailsAction.Request req =
            new GetPolicyFullDetailsAction.Request();
        req.patientNumber = p.Name;

        Test.startTest();
        List<GetPolicyFullDetailsAction.Response> res =
            GetPolicyFullDetailsAction.getPolicyDetails(
                new List<GetPolicyFullDetailsAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('No policy found'));
    }


    // 3️⃣ Patient + Policy EXISTS → Full details returned
    @IsTest
    static void testPolicyFound() {

        // Insert patient
        Patient__c p = new Patient__c(Name__c = 'Patient With Policy');
        insert p;

        // Requery to get AutoNumber Name (P-xxxx)
        p = [SELECT Name FROM Patient__c WHERE Id = :p.Id];

        // Insert provider
        Insurance_Provider__c provider = new Insurance_Provider__c(
            Name__c = 'Star Health Insurance'
        );
        insert provider;

        // Insert valid policy
        Insurance_Policy__c policy = new Insurance_Policy__c(
            PatientId__c = p.Id,
            Plan_Type__c = 'HMO',        // VALID PICKLIST
            Policy_Number__c = 'POL12345',
            Group_Number__c = 'GRP001',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addYears(1),
            Status__c = 'Active',        // VALID PICKLIST
            Coverage_Tier__c = 'Premium',
            Provider_Id__c = provider.Id
        );
        insert policy;

        GetPolicyFullDetailsAction.Request req =
            new GetPolicyFullDetailsAction.Request();
        req.patientNumber = p.Name;

        Test.startTest();
        List<GetPolicyFullDetailsAction.Response> res =
            GetPolicyFullDetailsAction.getPolicyDetails(
                new List<GetPolicyFullDetailsAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());

        GetPolicyFullDetailsAction.Response output = res[0];

        System.assertEquals('POL12345', output.policyNumber);
        System.assertEquals('GRP001', output.groupNumber);
        System.assertEquals('HMO', output.planType);
        System.assertEquals('Active', output.status);
        System.assertEquals('Premium', output.coverageTier);
        System.assertEquals('Star Health Insurance', output.providerName);

        System.assertNotEquals(null, output.startDate);
        System.assertNotEquals(null, output.endDate);

        System.assert(output.message.contains('full policy details'));
    }
}