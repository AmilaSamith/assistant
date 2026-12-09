import ballerina/ai;
import ballerina/file;

const string POLICIES_DIR = "./policies";

public function main() returns error? {
    check loadPolicies();
}

// Ingests every markdown policy document in the policies folder into the knowledge base.
function loadPolicies() returns error? {
    file:MetaData[] entries = check file:readDir(POLICIES_DIR);
    foreach file:MetaData entry in entries {
        if entry.dir || !entry.absPath.endsWith(".md") {
            continue;
        }
        ai:DataLoader loader = check new ai:TextDataLoader(entry.absPath);
        ai:Document|ai:Document[] documents = check loader.load();
        check hrPolicyKnowledgeBase.ingest(documents);
    }
}
