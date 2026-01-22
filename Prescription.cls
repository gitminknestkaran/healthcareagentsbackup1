public class Prescription {
    public class UserInput{
        @InvocableVariable(label='Patient Name' required=true)
        public String patientName;
        //@InvocableVariable(label='Doc Name' required=true)
        //public String docName;
    }
    public class PrescriptionDetails {
        @InvocableVariable
        public String prescriptionOutput;
    }
    @InvocableMethod(label='Get Patient Prescription Record' description='Gets the patients Prescription Record by PatientName')
    public static List<PrescriptionDetails> getPerscriptionDetails(List<UserInput>inputList){
        List<PrescriptionDetails> result= new List<PrescriptionDetails>();
        Set<String>patientName = new Set<String>();
        for(UserInput inputVar :inputList){
            patientName.add(inputVar.patientName);
        }
        System.debug('patientName'+patientName);
        
        Map<String, Id> patientNameToIdMap = new Map<String, Id>();
        for (Patient__c pat : [SELECT Id, Name__c FROM Patient__c WHERE Name__c IN :patientName]) {
            patientNameToIdMap.put(pat.Name__c, pat.Id);    
        }
        
        for(UserInput inputVar:inputList){
            
            PrescriptionDetails outVar = new PrescriptionDetails();
            
            if(!patientNameToIdMap.containsKey(inputVar.patientName)) {
                outVar.prescriptionOutput = 'Patient not found: ' + inputVar.patientName;
            } else {
				List<Prescription__c>patientPrescriptions = [SELECT Id,	Name,Doctor__r.Name,Patient__c FROM Prescription__c  
                                                             WHERE Patient__c = :patientNameToIdMap.get(inputVar.patientName)  LIMIT 1];
                System.debug('patientPrescriptions'+patientPrescriptions);
                System.debug('Patient Prescription'+patientPrescriptions);
                if(patientPrescriptions.isEmpty()){
                    outVar.prescriptionOutput = 'No medical history found for patient: ' + inputVar.patientName;
                }else{
                    Prescription__c pres = patientPrescriptions[0];
                    outVar.prescriptionOutput = 'Prescription for Patient' + inputVar.patientName +
                        			 'With Prescription Id- ' + pres.Name +
                                     ' | From Doctor: ' + pres.Doctor__r.Name ;            			
                }
                result.add(outVar);
            }  
    }
        return result;
    }
}