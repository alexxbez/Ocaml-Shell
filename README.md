# OCaml Shell

A simple Unix-like shell written in OCaml, created as a learning project.

## Features 

- **Basic shell functionality**: Execute commands, change directories
- **Command parsing**: Handles quoted arguments and basic escaping
- **PATH resolution**: Searches for executables in system PATH
- **Built-in commands**: `cd`, `exit`, `type`, `echo`

## Building

```bash
# Install dependencies (OCaml and Dune)
opam install dune

# Build the project
dune build

# Run the shell
dune exec shell
```

## Usage

```bash
# Start the shell
$ dune exec shell
$ ls -la
$ echo "Hello, world!"
$ cd /tmp
$ type ls      # Check if command exists
$ exit         # Exit the shell
```

## Key Components

1. **REPL (Read-Eval-Print Loop)**

    - Interactive command line interface

    - Handles user input and displays prompts

2. **Command Parser**

    - Splits input into command and arguments

    - Supports single quotes for argument grouping

    - Handles basic escaping

3. **Command Executor**

    Executes external programs using Unix system calls

    Searches PATH for executables

    Manages child processes

4. **Built-in Commands**

    - `cd`: Change directory

    - `exit`: Terminate shell

    - `type`: Check command existence

    - `echo`: Print arguments

    - `pwd`: Prints working directory
