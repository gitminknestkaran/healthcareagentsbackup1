@IsTest
public class GetPolicyCoverageActionTest {

    // 1) No patient found for given patientNumber
    @IsTest
    static void testNoPatientFound() {
        GetPolicyCoverageAction.Request req = new GetPolicyCoverageAction.Request();
        req.patientNumber = 'P-DOES-NOT-EXIST';

        Test.startTest();
        List<GetPolicyCoverageAction.Response> res =
            GetPolicyCoverageAction.getCoverage(
                new List<GetPolicyCoverageAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('No patient found'), res[0].message);
    }


    // 2) Patient exists but no insurance policy
    @IsTest
    static void testNoPolicyFound() {
        // Insert patient (Name is Auto Number, Name__c is text)
        Patient__c p = new Patient__c(Name__c = 'No Policy Patient');
        insert p;

        // Get the auto-number Name value used as patientNumber
        p = [SELECT Name FROM Patient__c WHERE Id = :p.Id];

        GetPolicyCoverageAction.Request req = new GetPolicyCoverageAction.Request();
        req.patientNumber = p.Name;

        Test.startTest();
        List<GetPolicyCoverageAction.Response> res =
            GetPolicyCoverageAction.getCoverage(
                new List<GetPolicyCoverageAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('No insurance policy found'),
                      'Unexpected message: ' + res[0].message);
    }


    // 3) Patient + policy but NO coverage items
    @IsTest
    static void testNoCoverageItems() {
        // Patient
        Patient__c p = new Patient__c(Name__c = 'No Items Patient');
        insert p;
        p = [SELECT Name FROM Patient__c WHERE Id = :p.Id];

        // Policy (minimal fields – add more if your org requires them)
        Insurance_Policy__c policy = new Insurance_Policy__c(
            PatientId__c = p.Id
        );
        insert policy;

        GetPolicyCoverageAction.Request req = new GetPolicyCoverageAction.Request();
        req.patientNumber = p.Name;

        Test.startTest();
        List<GetPolicyCoverageAction.Response> res =
            GetPolicyCoverageAction.getCoverage(
                new List<GetPolicyCoverageAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size());
        System.assert(res[0].message.contains('does not include any coverage items'),
                      'Unexpected message: ' + res[0].message);
    }


    // 4) Patient + policy + coverage items
    @IsTest
    static void testCoverageItemsReturned() {
        // Patient
        Patient__c p = new Patient__c(Name__c = 'Has Items Patient');
        insert p;
        p = [SELECT Name FROM Patient__c WHERE Id = :p.Id];

        // Policy
        Insurance_Policy__c policy = new Insurance_Policy__c(
            PatientId__c = p.Id
        );
        insert policy;

        // Coverage item (fill more fields if your org requires)
        Coverage_Item__c item = new Coverage_Item__c(
            Insurance_Policy_Id__c = policy.Id,
            Coverage_Percentage__c = 80,
            Max_Limit__c = 50000,
            Exclusions__c = 'Cosmetic procedures not covered',
            Procedure__c = 'Knee Surgery',
            Requires_PreAuth__c = true
        );
        insert item;

        GetPolicyCoverageAction.Request req = new GetPolicyCoverageAction.Request();
        req.patientNumber = p.Name;

        Test.startTest();
        List<GetPolicyCoverageAction.Response> res =
            GetPolicyCoverageAction.getCoverage(
                new List<GetPolicyCoverageAction.Request>{ req }
            );
        Test.stopTest();

        System.assertEquals(1, res.size(), 'One response expected');
        System.assertEquals('Here are the coverage items included in your policy.',
                            res[0].message);
        System.assertEquals(1, res[0].coverageItems.size(), 'One coverage item expected');

        GetPolicyCoverageAction.CoverageDetail detail = res[0].coverageItems[0];
        System.assertEquals('Knee Surgery', detail.procedure);
        System.assertEquals(80, detail.coveragePercentage);
        System.assertEquals(50000, detail.maxLimit);
        System.assertEquals(true, detail.requiresPreAuth);
    }
}