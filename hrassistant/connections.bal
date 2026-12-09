import ballerina/ai;

final ai:Wso2EmbeddingProvider hrPolicyEmbeddingProvider = check ai:getDefaultEmbeddingProvider();
final ai:InMemoryVectorStore hrPolicyVectorStore = check new ai:InMemoryVectorStore();
final ai:VectorKnowledgeBase hrPolicyKnowledgeBase =
        new ai:VectorKnowledgeBase(hrPolicyVectorStore, hrPolicyEmbeddingProvider);
