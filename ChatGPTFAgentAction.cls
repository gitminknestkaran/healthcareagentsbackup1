public class ChatGPTFAgentAction {
 // Define Input Structure for Flow
    public class Input {
        @InvocableVariable(label='Prompt' description='Text prompt to send to ChatGPT' required=true)
        public String prompt;
    }

    // Define Output Structure for Flow
    public class Output {
        @InvocableVariable(label='Response' description='Response text from ChatGPT')
        public String response;
    }

    // Expose to Flow
    @InvocableMethod(label='Ask ChatGPT' description='Sends a prompt to ChatGPT and returns the response')
    public static List<Output> askChatGPTFromFlow(List<Input> inputs) {
        List<Output> results = new List<Output>();

        for (Input i : inputs) {
            Output o = new Output();
            o.response = ChatGPTService.askChatGPT(i.prompt); // call your existing method
            results.add(o);
        }

        return results;
    }
}