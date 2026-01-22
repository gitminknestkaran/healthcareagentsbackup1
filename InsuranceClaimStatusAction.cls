public with sharing class InsuranceClaimStatusAction {

    @InvocableMethod(
        label='Fetch Insurance Claim Status'
        description='Fetches status and details for an Insurance Claim'
    )
    public static List<ClaimStatusResponse> fetchClaimStatus(
        List<ClaimStatusRequest> requests
    ) {
        List<ClaimStatusResponse> responses = new List<ClaimStatusResponse>();

        for (ClaimStatusRequest req : requests) {
            ClaimStatusResponse res = new ClaimStatusResponse();

            try {
                Insurance_Claim__c claim = [
                    SELECT
                        Id,
                        Name,
                        Claim_Status__c,
                        Claim_Type__c,
                        Claimed_Amount_c__c,
                        Estimated_Amount__c,
                        PreAuth_Status__c,
                        Denial_Reason__c,
                        Partial_Approval_Reason__c,
                        Settlement_Date__c
                    FROM Insurance_Claim__c
                    WHERE Id = :req.claimIdentifier
                       OR Name = :req.claimIdentifier
                    LIMIT 1
                ];

                res.claimFound = true;
                res.claimNumber = claim.Name;
                res.claimStatus = claim.Claim_Status__c;
                res.claimType = claim.Claim_Type__c;
                res.approvedAmount = claim.Claimed_Amount_c__c;
                res.estimatedAmount = claim.Estimated_Amount__c;
                res.preAuthStatus = claim.PreAuth_Status__c;
                res.denialReason = claim.Denial_Reason__c;
                res.partialApprovalReason = claim.Partial_Approval_Reason__c;
                res.settlementDate = claim.Settlement_Date__c;

            } catch (Exception e) {
                res.claimFound = false;
                res.errorMessage = 'No insurance claim found for the provided identifier.';
            }

            responses.add(res);
        }

        return responses;
    }

    // ---------- Request Wrapper ----------
    public class ClaimStatusRequest {
        @InvocableVariable(
            label='Claim Identifier'
            description='Insurance Claim Id or Claim Number'
            required=true
        )
        public String claimIdentifier;
    }

    // ---------- Response Wrapper ----------
    public class ClaimStatusResponse {
        @InvocableVariable public Boolean claimFound;
        @InvocableVariable public String claimNumber;
        @InvocableVariable public String claimStatus;
        @InvocableVariable public String claimType;
        @InvocableVariable public Decimal approvedAmount;
        @InvocableVariable public Decimal estimatedAmount;
        @InvocableVariable public String preAuthStatus;
        @InvocableVariable public String denialReason;
        @InvocableVariable public String partialApprovalReason;
        @InvocableVariable public Date settlementDate;
        @InvocableVariable public String errorMessage;
    }
}