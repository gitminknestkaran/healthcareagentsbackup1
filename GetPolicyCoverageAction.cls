public with sharing class GetPolicyCoverageAction {

    public class Request {
        @InvocableVariable(required=true 
            description='Patient AutoNumber value from the Patient record (e.g., P-000123).')
        public String patientNumber;
    }

    public class CoverageDetail {
        @InvocableVariable(description='Coverage item name or ID.')
        public String coverageId;

        @InvocableVariable(description='Percentage of coverage provided by the plan.')
        public Decimal coveragePercentage;

        @InvocableVariable(description='Maximum coverage limit for this item.')
        public Decimal maxLimit;

        @InvocableVariable(description='Any exclusions that apply to this coverage item.')
        public String exclusions;

        @InvocableVariable(description='The medical procedure or service being covered.')
        public String procedure;

        @InvocableVariable(description='Whether the procedure requires pre-authorization.')
        public Boolean requiresPreAuth;
    }

    public class Response {
        @InvocableVariable(description='AI-friendly summary of the coverage items.')
        public String message;

        @InvocableVariable(description='List of all coverage details for the policy.')
        public List<CoverageDetail> coverageItems;
    }

    @InvocableMethod(
        label='Get Policy Coverage Details'
        description='Returns all coverage items for the patient’s insurance policy using the patient’s AutoNumber.'
    )
    public static List<Response> getCoverage(List<Request> requests) {

        List<Response> results = new List<Response>();

        for (Request req : requests) {

            Response res = new Response();
            res.coverageItems = new List<CoverageDetail>();

            // -------------------------------------
            // STEP 1 — Find Patient via AutoNumber
            // -------------------------------------
            List<Patient__c> patientList = [
                SELECT Id, Name
                FROM Patient__c
                WHERE Name = :req.patientNumber
            ];

            if (patientList.isEmpty()) {
                res.message = 'No patient found with Patient Number: ' + req.patientNumber;
                results.add(res);
                continue;
            }

            Id patientId = patientList[0].Id;

            // -------------------------------------
            // STEP 2 — Find Insurance Policy
            // -------------------------------------
            List<Insurance_Policy__c> policyList = [
                SELECT Id
                FROM Insurance_Policy__c
                WHERE PatientId__c = :patientId
                LIMIT 1
            ];

            if (policyList.isEmpty()) {
                res.message = 'No insurance policy found for Patient Number: ' + req.patientNumber;
                results.add(res);
                continue;
            }

            Id policyId = policyList[0].Id;

            // -------------------------------------
            // STEP 3 — Retrieve Coverage Items
            // -------------------------------------
            List<Coverage_Item__c> items = [
                SELECT 
                    Name,
                    Coverage_Percentage__c, 
                    Max_Limit__c,
                    Exclusions__c,
                    Procedure__c,
                    Requires_PreAuth__c
                FROM Coverage_Item__c
                WHERE Insurance_Policy_Id__c = :policyId
                ORDER BY Name
            ];

            if (items.isEmpty()) {
                res.message = 'Your policy does not include any coverage items.';
                results.add(res);
                continue;
            }

            // -------------------------------------
            // STEP 4 — Build Coverage Responses
            // -------------------------------------
            for (Coverage_Item__c c : items) {
                CoverageDetail detail = new CoverageDetail();

                detail.coverageId         = c.Name;
                detail.coveragePercentage = c.Coverage_Percentage__c;
                detail.maxLimit           = c.Max_Limit__c;
                detail.exclusions         = c.Exclusions__c;
                detail.procedure          = c.Procedure__c;
                detail.requiresPreAuth    = c.Requires_PreAuth__c;

                res.coverageItems.add(detail);
            }

            res.message = 'Here are the coverage items included in your policy.';

            results.add(res);
        }

        return results;
    }
}