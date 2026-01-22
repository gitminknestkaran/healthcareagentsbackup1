public class ChatGPTService {
    public static String askChatGPT(String prompt){
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:OpenAIChatGPT/v1/chat/completions');
        req.setMethod('POST');
        req.setHeader('Content-Type','application/json');
        req.setTimeout(120000); // ✅ Increase timeout to 2 minutes
        //Build the Request body for GPT- 3.5
        Map<String,Object> bodyMap = new Map<String,Object>{
            'model' => 'gpt-4o-mini',
                'messages' => new List<Object>{
                    new Map<String,String>{
                       'role' =>'user',
                       'content' => prompt 
                    }
                    
                },'temperature' =>0.7
        };
            req.setBody(JSON.serialize(bodyMap));
        Http http = new Http();
        HttpResponse res;
        try{
            res = http.send(req);
            if(res.getStatusCOde()==200){
                Map<String,Object> result = (Map<String,Object>)JSON.deserializeUntyped(res.getBody());
                List<Object>choices = (List<Object>) result.get('choices');
                Map<String,Object> choice = (Map<String,Object>)choices[0];
                Map<String,Object>message = (Map<String,Object>)choice.get('message');
                return(String) message.get('content');
            }else{
                return 'Error: ' + res.getStatusCode() + '-' + res.getBody();
            }
        }catch(Exception e){
            return 'Exception: ' + e.getMessage();
        }
    }
}