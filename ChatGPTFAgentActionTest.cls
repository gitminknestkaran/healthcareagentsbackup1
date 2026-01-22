@IsTest
public class ChatGPTFAgentActionTest {

    // Mock ChatGPT API Response
    private class ChatGPTMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"response":"Mock ChatGPT Reply"}');
            return res;
        }
    }

    @IsTest
    static void testAskChatGPTFromFlow() {

        // Mock HTTP call used inside ChatGPTService
        Test.setMock(HttpCalloutMock.class, new ChatGPTMock());

        // Prepare input
        ChatGPTFAgentAction.Input input = new ChatGPTFAgentAction.Input();
        input.prompt = 'Hello ChatGPT';

        List<ChatGPTFAgentAction.Input> inputs = new List<ChatGPTFAgentAction.Input>{ input };

        Test.startTest();
        List<ChatGPTFAgentAction.Output> results =
            ChatGPTFAgentAction.askChatGPTFromFlow(inputs);
        Test.stopTest();

        // Assertions
        System.assertEquals(1, results.size(), 'Expected one output');
        System.assertNotEquals(null, results[0].response, 'Response must not be null');
    }
}