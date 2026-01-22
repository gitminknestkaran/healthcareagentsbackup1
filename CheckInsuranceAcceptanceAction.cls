public with sharing class CheckInsuranceAcceptanceAction {

    public class Request {
        @InvocableVariable(required=true)
        public String providerName;
    }

    public class Response {
        @InvocableVariable
        public Boolean accepted;

        @InvocableVariable
        public String message;
    }

    @InvocableMethod(label='Check Insurance Acceptance'
                     description='Checks if an insurance provider exists in Insurance_Provider__c and whether it is accepted.')
    public static List<Response> check(List<Request> requests) {
        List<Response> results = new List<Response>();

        for (Request req : requests) {
            Response res = new Response();

            String input = '%' + req.providerName.trim().toLowerCase() + '%';

            // Query including Accepted__c field
            List<Insurance_Provider__c> matches = [
                SELECT Id, Name__c, Accepted_By_Hospital__c
                FROM Insurance_Provider__c
                WHERE Name__c LIKE :input
                LIMIT 1
            ];

            if (!matches.isEmpty()) {
                Insurance_Provider__c provider = matches[0];

                if (provider.Accepted_By_Hospital__c == true) {
                    res.accepted = true;
                    res.message = 'Yes, we accept insurance from ' + provider.Name__c + '.';
                } else {
                    res.accepted = false;
                    res.message = 'No, we do not accept insurance from ' + provider.Name__c + '.';
                }

            } else {
                res.accepted = false;
                res.message = 'No, we do not accept insurance from ' + req.providerName + '.';
            }

            results.add(res);
        }

        return results;
    }
}