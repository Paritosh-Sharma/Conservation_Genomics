---
title: Permissions and Processes
parent: Linux Basics
nav_order: 6
---

# Permissions and Processes

These commands help students understand file access and running jobs on Linux systems.

## 1. `chmod`

Changes file permissions.

### Syntax

```bash
chmod permissions filename
```

### Common examples

```bash
chmod +x script.sh
chmod 644 notes.txt
chmod 755 run_pipeline.sh
```

### Why it matters

Scripts often need execute permission before they can be run.

## 2. `chown`

Changes file ownership.

### Syntax

```bash
chown user filename
```

### Example

```bash
chown user1 results.txt
```

### Note

This is more common for system administration and shared servers.

## 3. `ps`

Shows running processes.

### Syntax

```bash
ps
```

### Important flags

- `ps -u username` : show processes for a user
- `ps -ef` : full process list

### Examples

```bash
ps -u asus
ps -ef
```

## 4. `top`

Displays live system activity.

### Syntax

```bash
top
```

### Why it matters

Useful for checking CPU and memory use during analysis.

## 5. `kill`

Stops a running process using its process ID.

### Syntax

```bash
kill PID
```

### Important forms

- `kill -9 PID` : force stop a process

### Examples

```bash
kill 12345
kill -9 12345
```

### Warning

Use `kill -9` carefully because it forcefully terminates a process.

## 6. `history`

Shows previously used commands.

### Syntax

```bash
history
```

### Why it matters

Helpful for repeating or teaching commands that were run earlier.

## 7. `man`

Opens the manual page for a command.

### Syntax

```bash
man command_name
```

### Example

```bash
man grep
man ls
```

### Why it matters

Encourages students to learn how to explore command documentation independently.
