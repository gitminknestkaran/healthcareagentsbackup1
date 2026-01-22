public class GetMedicalReport {
    public class MedicalRecordInput {
        @InvocableVariable(label='Patient Name' required=true)
        public String patientName;
    }
    
    public class MedicalRecordOutput {
        @InvocableVariable
        public String message;
    }
    
    @InvocableMethod(label='Get Patient Medical Record' description='Gets the patients medical Record by PatientName')
    public static List<MedicalRecordOutput> getMedicalRecord(List<MedicalRecordInput>inputList){    
    
         List<MedicalRecordOutput> result= new List<MedicalRecordOutput>();
        
        Set<String>patientNames = new Set<String>();
        for(MedicalRecordInput inputVar :inputList){
            patientNames.add(inputVar.patientName);
        }
        System.debug('patientNames'+patientNames);
        
        Map<String, Id> patientMap = new Map<String, Id>();
        for (Patient__c pat : [SELECT Id, Name__c FROM Patient__c WHERE Name__c IN :patientNames]) {
            patientMap.put(pat.Name__c, pat.Id);    
        }
        System.debug('patientMap'+patientMap);
        
        for(MedicalRecordInput inputVar:inputList){
            
            MedicalRecordOutput outVar = new MedicalRecordOutput();
            
            if(!patientMap.containsKey(inputVar.patientName)) {
                outVar.message = 'Patient not found: ' + inputVar.patientName;
            } else {
				List<Medical_Record__c>medicalRecordbyPatient = [SELECT Id,Name,Date__c, Details__c, Patient__c,Type__c
                                                                 FROM Medical_Record__c  WHERE Patient__c = :patientMap.get(inputVar.patientName)  LIMIT 1];
                System.debug('Medical History'+medicalRecordbyPatient);
                if(medicalRecordbyPatient.isEmpty()){
                    outVar.message = 'No medical history found for patient: ' + inputVar.patientName;
                }else{
                    Medical_Record__c mh = medicalRecordbyPatient[0];
                    outVar.message = 'Medical Record for ' + inputVar.patientName +
                        			 'Medical Record No- ' + mh.Name +
                                     ' | Date: ' + mh.Date__c +
                                     ' | Type: ' + mh.Type__c +
                                     ' | Details: ' + mh.Details__c ;
                        			
                }
                result.add(outVar);
            }
           
    
    }
     return result;   
}
}