trigger InsuranceCliamTrigger on Insurance_Claim__c (before insert,after insert) {
	InsuranceCliamTriggerDispatcher.dispatch(Trigger.OperationType);
}