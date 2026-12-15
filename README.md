# Grammar Generated, Mutated, and Injected Benchmark (GGMIB) Tool 

The Grammar Generated, Mutated, and Injected Benchmark (GGMIB) tool is a framework for creating code clone benchmarks. The tool is meant for researchers who are intersted in experimenting with several different types of benchmarks to be able to see the effectiveness of each one against four code clone detectors CCDs of different types NiCad (text-based), CloneWorks (token-based), Tamer (tree-based), and StoneDetector (graph-based). 

To begin, one can first establish their source corpus by specifying their "genre", a configuration for the generator to  steer the source code to be of a particular shape e.g. "deep nested if" and "shallow" methods. The command below is an example of making a source corpus via the "deepNestedIf" genre.  
```
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 15, rules = ("if": rule(weight = 6))));
```
Upon a completed run, the source corpus can be observed in the CustomDataSet/default/ directory.

To obtain a reference corpus to serve as the "ground truth" for the code clone detectors, the user must run the Type1Mutator and/or the Type2Mutator. Each are responsible for selection of original fragments, mutation into a type-1/2 clone, and injection into a separate file. By the end, these injections form clone pairs between themselves and the original fragment which are then recorded in clones.csv(the reference corpus). Lastly, the evaluation procedure will begin comparing the reported clone pairs against the "ground truth" pairs within the reference corpus, producing recall and precision values for each of the detectors. The command below is an example of making the reference corpus and running an evaluation via the Type-1 mutator.
```
Type1Mutator::main(genreName = "DeepNestedIf", injections = 1);
```
Upon succesfully running the Type-1 mutator, the results can be viewed in the respective CustomDataSet_T1/<genreName> folder under the "results.txt" file. Below is an example for the "DeepNestedIf" genre. 

## AI Disclosure
Generative AI was used in the process of developing this project and setting up the Docker container. All of the Rascal code has been throroughly reviewed and edited with comments indicating specific design decisions that were influenced with the support of GenAI. Links to the documentation are provided within the comments. 

## Procedure

```mermaid
flowchart TD
    U1[/"User Input: N files, M methods,<br/>seed, maxDepth E.g. <br/><br/>Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 15, rules = (#quot;if#quot;: rule(weight = 6))));"/]
    U2[/"User Input: genreName and number of Injections<br/>E.g.<br/>Type1Mutator::main(genreName = #quot;DeepNestedIf#quot;, injections = 1);"/]
    G["&lt;b&gt;Generation.rsc&lt;/b&gt;<br/>generates Gen1.java … GenN.java, each with M random methods<br/>derived from ReducedJavaGrammar,<br/>each method having a unique shape"]
    M["Type1Mutator.rsc / Type2Mutator.rsc<br/>(uses Mutate.rsc, Evaluate.rsc)<br/>Iterates in pairs in the source corpus.<br/>(Gen1.java, Gen2.java)...(Gen[N-1].java, Gen[N].java). <br/>An original method is selected from the left file(odd file), mutated into a Type-1/2 clone, <br/>and injected into the right(even) file.<br/>Reference Corpus #quot;ground truth#quot; <br/>is then recorded in functions.csv <br/>and clones.csv"]
    D["Detectors<br/>NiCad, CloneWorks, <br/>Tamer, StoneDetector"]
    E["&lt;b&gt;Evaluate.rsc&lt;/b&gt;<br/>Parses raw detector output <br/>using regex patterns <br/>and organizing the reported <br/>pairs in our list[Pair] format of <br/>[&lt; &lt;fileDir, fileName, startLine, endLine&gt;,<br/> &lt;fileDir, fileName, startLine, endLine&gt; &gt;,...] <br/><br/>The reference corpus is parsed into <br/>the same list[Pair] format <br/>and is compared against the <br/>reported pairs such that we <br/>calculate the recall and precision <br/>per detector, outputting the results<br/> to CustomDataSet(T1/T2)/&lt;genreName&gt;/#quot;results.txt#quot;"]
    F1[("CustomDataSet/default/<br/>Gen1.java … GenN.java")]
    F2[("CustomDataSet_T1/T2<br/>&lt;genreName&gt;/dataset/Gen1.java-GenN.java")]
    F3[("Reference Corpus #quot;Ground Truth#quot;<br/>organized into the files <br/>functions.csv, clones.csv")]
    F4[("Raw detector output")]
    U1 --> G
    G --> F1
    F1 --> M
    U2 --> M
    M --> F2
    M --> F3
    F2 --> D
    M -->|"exec(bash,  ...) on each detector with their<br/> desired configurations"| D
    D --> F4
    F4 --> E
    F3 --> E

```


## Requirements

| Component | Version used | Notes |
|---|---|---|
| Rascal | 0.43.0 (from `pom.xml`) | Rascal VS Code extension, REPL started in this folder |
| Java  | OpenJDK 25 |  |
| TXL | FreeTXL 10.8b | Needed by NiCad and CloneWorks; download from https://www.txl.ca/ |
| NiCad | 6.2 | From https://www.txl.ca/; our configs in `tools/nicad-config/` |
| CloneWorks | git `4e9f55b` | https://github.com/jeffsvajlenko/CloneWorks |

## Docker

Upon cloning the project, we have provideda Dockerfile that can be used to open it in a docker container. The TXL and NiCad files will first need to be downloaded as shown below

1. **Get TXL and NiCad.** txl.ca has no direct download links, so download them by hand from https://www.txl.ca/ and put
   them in `tools/vendor/`: 
   - FreeTXL for Linux 64-bit e.g. txl-local.linux64.tar.gz
   - NiCad e.g. `NiCad-6.2.tar.gz`

Thereafter, we recommend opening the project in VSCode with the "devcontainers" extension, running the "reopen in container and rebuild". It will give a prompt to download Java and the setup should be complete. 

### Generator
The main configuration options are shown below
```rascal
Generation::main(
    files   = 100,                 // default 100
    methods = 3,                   // default 3, per file
    cfg     = genConfig(
        seed        = 42,          
        maxDepth    = 10,
        rules       = (
            "if":  rule(weight = 4, maxUses = 2),  // favoured, at most 2 per method
            "mul": rule(weight = 2),
            "NumType.FloatType": rule(veto = true) // no float or double
        ),
        forcedOrder = ["exprStm", "if"],  // default [] (none)
        forcedBoost = 10,
        debug       = false
    )
);
```

### Mutators

Each run writes to `CustomDataSet_T1/<genreName>/` or `CustomDataSet_T2/<genreName>/`. An existing folder with the same genreName will be deleted.

The options for the Type1Mutator.rsc and Type2Mutator.rsc are shown

```rascal
Type1Mutator::main(
    genreName            = "NestedIf",
    nicadConfig          = "t1small",  // NiCad
    cloneworksSimilarity = 1.0,        // CloneWorks
);
```

## Detector settings

Values shown are the defaults. **Arguments** can be passed to the mutator's `main` as shown previosuly. **Hardcoded** settings can only be changed by editing the file directly.

| Detector | Setting | Type-1 | Type-2 | How to change |
|---|---|---|---|---|
| NiCad 6.2 (text, normalisation) | config | `t1small`: `minsize=1`, `rename=none` | `t2small`: `minsize=1`, `rename=consistent` | argument `nicadConfig` |
| CloneWorks (token) | `-s` similarity | 1.0 | 1.0 | argument `cloneworksSimilarity` |
| | `-c` config | `type1` | `type2systematic` | hardcoded: CloneWorks command in the mutator |
| | `-mil` minimum lines | 1 | 1 | hardcoded: CloneWorks command in the mutator |

Some detectors require external tinkering to configure such as NiCad, Tamer, and StoneWorks. For NiCad, the configuration files have the ".cfg" file extension and can be modified in the ~/NiCad-6.2/config/ directory. Tamer's configuration can be modified within it's source code at ~/Tamer/sourcecode/src/main/java/org/example/main.java under the variable "final_verify_score". StoneWorks' configuration can be modified in its source code as well at ~/StoneDetector/config/default.properties under the variable name "THRESHOLD". 


## Running Experiments 
Below are the sample experiments that we found interesting, but more combinations of configurations can be specified: 
```
// 1. DeepNestedIf: long if chains
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 15, rules = ("if": rule(weight = 6))));
Type1Mutator::main(genreName = "DeepNestedIf", injections = 2);
Type2Mutator::main(genreName = "DeepNestedIf", injections = 2);
// 2. Shallow: very small trees
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 3));
Type1Mutator::main(genreName = "Shallow", injections = 2);
Type2Mutator::main(genreName = "Shallow", injections = 2);
// 3. NoDecl: statements only, no local variables
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10,
rules = ("BlockStm.LocalVarDecStm": rule(veto = true))));
Type1Mutator::main(genreName = "NoDecl", injections = 2);
Type2Mutator::main(genreName = "NoDecl", injections = 2);
// 4. CompoundAssign: only +=, -=, *= among assignments
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10,
rules = ("StmExpr.Assign": rule(weight = 6), "assign": rule(veto = true))));
Type1Mutator::main(genreName = "CompoundAssign", injections = 2);
Type2Mutator::main(genreName = "CompoundAssign", injections = 2);
// 5. IncrDecrOrdered: only ++ and --, with ++x before x--
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10,
rules = ("StmExpr.Assign": rule(veto = true)),
forcedOrder = ["preIncr", "postDecr"]));
Type1Mutator::main(genreName = "IncrDecrOrdered", injections = 2);
Type2Mutator::main(genreName = "IncrDecrOrdered", injections = 2);
// 6. EqualityOnly: if conditions use only == and !=
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10,
rules = ("if": rule(weight = 4), "lt": rule(veto = true), "gt": rule(veto = true),
"ltEq": rule(veto = true), "gtEq": rule(veto = true))));
Type1Mutator::main(genreName = "EqualityOnly", injections = 2);
Type2Mutator::main(genreName = "EqualityOnly", injections = 2);
// 7. BooleanDecls: many declarations, boolean is the only type
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10,
rules = ("PrimType.NumType": rule(veto = true),
"BlockStm.LocalVarDecStm": rule(weight = 4))));
Type1Mutator::main(genreName = "BooleanDecls", injections = 2);
Type2Mutator::main(genreName = "BooleanDecls", injections = 2);
// 8. FewIfsLongExpr: one if at most, more multiplication
Generation::main(files = 160, cfg = genConfig(seed = 42, maxDepth = 10,
rules = ("if": rule(maxUses = 1), "mul": rule(weight = 2)),
forcedOrder = ["if"]));
Type1Mutator::main(genreName = "FewIfsLongExpr", injections = 2);
Type2Mutator::main(genreName = "FewIfsLongExpr", injections = 2);
```
## Building Tamer 
cd ~/Tamer/sourcecode && mvn -q -Dmaven.test.skip=true package

## Checking Progress 
Running the mutators can take quite a while, especially because they also run the CCDs... To check progress you can run 
```powershell
Get-ChildItem j:\CloneBenchmarks\BenchmarkGeneration\CustomDataSet_T2\DeepNestedIf | Sort-Object LastWriteTime | Select-Object -Last 3 Name, LastWriteTime
```
 
