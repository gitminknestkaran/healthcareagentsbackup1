public class InsuranceCliamTriggerDispatcher {
    public static void dispatch(system.TriggerOperation operationType){
        switch on operationType{
            WHEN BEFORE_UPDATE{
                
            }
            WHEN AFTER_INSERT{
				InsuranceCliamHandler.createOppAndClaim(Trigger.new);
                InsuranceCliamHandler.createClaimDocuments(Trigger.New);
            }
        }
    }
}