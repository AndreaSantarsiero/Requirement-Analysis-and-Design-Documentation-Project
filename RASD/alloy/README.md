# Alloy Model Overview

This directory contains the Alloy specification used for the formal analysis of the system requirements defined in the RASD.

---

## File Structure

- **`domain.als`**  
  Defines the *static domain model*: core signatures (entities) and domain facts (invariants that must always hold).

- **`actions.als`**  
  Specifies the *dynamic behavior* of the system as predicates: operations, state transitions, and their pre/postconditions.

- **`assertions.als`**  
  Collects the *properties to be checked*: safety, consistency, and other requirements expressed as Alloy `assert` statements.

- **`main.als`**  
  Entry point of the model. Opens the other modules and defines representative `run` and `check` commands used in the analysis.

---

## How to execute

1. Make sure you have at least Java 17
    ```bash
    java -version
    ```

    in case you have a lower release, update it:
    ```bash
    sudo apt update
    sudo apt install openjdk-17-jdk
    ```

2. Download Alloy 6.2
    ```bash
    cd ~/Downloads
    wget https://github.com/AlloyTools/org.alloytools.alloy/releases/download/v6.2.0/org.alloytools.alloy.dist.jar -O alloy.jar
    ```

3. Make Alloy globally executable with a launcher script
    ```bash
    # move the jar
    sudo mv ~/Downloads/alloy.jar /usr/local/bin/

    # create a script named alloy
    echo -e '#!/bin/bash\njava -jar /usr/local/bin/alloy.jar' | sudo tee /usr/local/bin/alloy
    sudo chmod +x /usr/local/bin/alloy
    ```

4. Launch Alloy
    The following command will open the Alloy Analyzer GUI, where you can load the .als files and run the analysis
    ```bash
    alloy
    ```
