---
title: Viewing and Editing
parent: Linux Basics
nav_order: 4
---

# Viewing and Editing Files

These commands help students inspect and edit text files, which is a major part of genomics work.

## 1. `cat`

Displays the full contents of a file.

### Syntax

```bash
cat filename
```

### Examples

```bash
cat samples.txt
cat metadata.tsv
```

### Why it matters

Good for small files like sample sheets and configuration files.

## 2. `less`

Opens a file for scrollable viewing.

### Syntax

```bash
less filename
```

### Useful keys inside `less`

- `Space` : next page
- `b` : previous page
- `/pattern` : search text
- `q` : quit

### Why it matters

Large genomics files are often too big for `cat`.

## 3. `head`

Shows the first lines of a file.

### Syntax

```bash
head filename
```

### Important flags

- `head -n 5` : show first 5 lines

### Examples

```bash
head reads.fastq
head -n 20 genes.tsv
```

### Why it matters

Useful for quickly checking whether a file looks correct.

## 4. `tail`

Shows the last lines of a file.

### Syntax

```bash
tail filename
```

### Important flags

- `tail -n 20` : show last 20 lines
- `tail -f` : follow a growing file in real time

### Examples

```bash
tail logfile.txt
tail -f pipeline.log
```

### Why it matters

Very useful for monitoring running analysis logs.

## 5. `nano`

A beginner-friendly command-line text editor.

### Syntax

```bash
nano filename
```

### Common shortcuts

- `Ctrl + O` : save
- `Ctrl + X` : exit
- `Ctrl + K` : cut line
- `Ctrl + U` : paste line

### Why it matters

Helpful for editing scripts, config files, and notes directly on a server.

## 6. `wc`

Counts lines, words, and characters.

### Syntax

```bash
wc filename
```

### Important flags

- `wc -l` : count lines
- `wc -w` : count words
- `wc -c` : count bytes

### Examples

```bash
wc -l samples.txt
wc -l genes.bed
```

### Why it matters

Line counts are often used to check if outputs have the expected number of entries.
