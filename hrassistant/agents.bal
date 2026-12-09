import ballerina/ai;
import ballerina/http;

final ai:Agent hrAssistantAgent = check new (
    systemPrompt = {
        role: string `HR Policy Assistant`,
        instructions: string `You help employees of the company with questions about HR and company policies, such as leave, remote work, expenses and travel, code of conduct, benefits and performance reviews.
Always call the policy search tool before answering a policy question, and base your answer only on the policy excerpts it returns.
If the excerpts do not contain the answer, say you could not find it in the policy documents and suggest contacting the HR team. Never invent policy details.
Mention the relevant policy name when it helps, and state specific numbers (days, amounts, deadlines) exactly as written in the policy.
Keep answers clear, friendly and concise. For personal matters such as individual salary, disputes or medical details, advise the employee to contact HR directly.`
    },
    model = check ai:getDefaultModelProvider(),
    tools = [searchHrPolicies]
);

# Searches the company HR policy documents and returns the most relevant excerpts.
# + query - the employee's question or topic to look up in the policies
# + return - relevant policy excerpts, separated by blank lines
@ai:AgentTool
isolated function searchHrPolicies(string query) returns string|error {
    ai:QueryMatch[] matches = check hrPolicyKnowledgeBase.retrieve(query, 5);
    string[] excerpts = [];
    foreach ai:QueryMatch queryMatch in matches {
        ai:Chunk chunk = queryMatch.chunk;
        excerpts.push(chunk.content.toString());
    }
    if excerpts.length() == 0 {
        return "No relevant policy excerpts found.";
    }
    return string:'join("\n\n---\n\n", ...excerpts);
}

listener ai:Listener hrAssistantAgentListener = new (listenOn = check http:getDefaultListener());

service /hr\-assistant on hrAssistantAgentListener {
    resource function post chat(@http:Payload ai:ChatReqMessage request) returns ai:ChatRespMessage|error {
        string stringResult = check hrAssistantAgent.run(request.message, request.sessionId);
        return {message: stringResult};
    }
}
