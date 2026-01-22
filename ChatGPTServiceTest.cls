@IsTest
public class ChatGPTServiceTest {

    // 1️⃣ Success mock – returns valid GPT JSON
    private class SuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type','application/json');
            res.setBody('{"choices":[{"message":{"content":"Mock Success Reply"}}]}');
            return res;
        }
    }

    // 2️⃣ Error mock – returns non-200 code
    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('Bad Request');
            return res;
        }
    }

    // 3️⃣ Exception mock – simulate http.send throwing error
    private class ExceptionMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            // Returning null forces http.send(req) to throw an exception
            return null;
        }
    }


    @IsTest
    static void testSuccessResponse() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        String result = ChatGPTService.askChatGPT('Hello');
        Test.stopTest();

        System.assertEquals('Mock Success Reply', result);
    }


    @IsTest
    static void testErrorResponse() {
        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Test.startTest();
        String result = ChatGPTService.askChatGPT('Hello');
        Test.stopTest();

        System.assert(result.startsWith('Error:'), 'Should return error message');
    }

}