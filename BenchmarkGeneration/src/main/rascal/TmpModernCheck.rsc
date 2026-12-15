module TmpModernCheck

import IO;
import String;
import ParseTree;
import Generation;
import ModernJava;
import Type2Mutator;
// 9. ModernJava: var declarations and text block assignments (Java 10/15)
// Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10, rules = ("localVarDecVar": rule(weight = 4), "StmExpr.Assign": rule(weight = 4), "assignTextBlock": rule(weight = 4))));
// Type1Mutator::main(genreName = "ModernJava", injections = 2);
// Type2Mutator::main(genreName = "ModernJava", injections = 2);
void main(int n = 40) {
    rules = ("switchExpr": rule(weight = 3), "switchStm": rule(weight = 2), "localVarDecVar": rule(weight = 3),
             "assignTextBlock": rule(weight = 4), "switchExprYield": rule(weight = 3));
    str body = "";
    int bad = 0;
    for (k <- [0..n]) {
        <seed, t> = generate(config = genConfig(seed = 100 + k, maxDepth = 7, rules = rules));
        str code = replaceAll(replaceAll(unparse(t), "{ ", "{\n"), "; ", ";\n");
        str cls = "class C<k> {\n<code>\n}\n";
        try {
            Tree pt = parse(#start[CompilationUnit], cls);
            if (/amb(_) := pt) { println("AMB seed <seed>"); bad += 1; }
            for (/MethodDec m := pt) {
                str r = unparse(renameIds(m, {}));
                if (/\bvar\b/ := code && /\bvar\b/ !:= r) { println("var renamed, seed <seed>"); bad += 1; }
            }
        } catch value e: { println("PARSE FAIL seed <seed>: <e>\n<cls>"); bad += 1; }
        body += "<code>\n\n";
    }
    writeFile(|cwd:///tmpmodern/All.java|, "class All {\n<body>}\n");
    println("done, problems: <bad>");
}
