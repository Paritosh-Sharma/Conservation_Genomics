---
title: Navigation and Files
parent: Linux Basics
nav_order: 2
---

# Navigation and File Management

This file covers the Linux commands students should learn first.

## 1. `pwd`

Prints the current working directory.

### Syntax

```bash
pwd
```

### Why it matters

Helps you confirm where you are before running commands on important data.

## 2. `ls`

Lists files and directories.

### Syntax

```bash
ls
```

### Important flags

- `ls -l` : long format with permissions, owner, size, and date
- `ls -a` : show hidden files
- `ls -h` : human-readable file sizes, usually used with `-l`
- `ls -lt` : sort by modification time
- `ls -lh` : long format with readable file sizes

### Examples

```bash
ls -lh
ls -la
ls -lt
```

### Why it matters

Useful for checking FASTQ files, result folders, and hidden configuration files.

## 3. `cd`

Changes directory.

### Syntax

```bash
cd path/to/directory
```

### Common forms

- `cd ..` : go one directory up
- `cd ~` : go to home directory
- `cd -` : go to previous directory

### Examples

```bash
cd /data/project1
cd ..
cd ~
```

## 4. `mkdir`

Creates a directory.

### Syntax

```bash
mkdir directory_name
```

### Important flags

- `mkdir -p` : create parent directories if needed

### Examples

```bash
mkdir results
mkdir -p project/raw_data/fastq
```

### Why it matters

Good directory structure is important for clean genomics projects.

## 5. `touch`

Creates an empty file or updates file timestamp.

### Syntax

```bash
touch filename
```

### Examples

```bash
touch notes.txt
touch sample_list.txt
```

## 6. `cp`

Copies files or directories.

### Syntax

```bash
cp source destination
```

### Important flags

- `cp -r` : copy directories recursively
- `cp -i` : ask before overwrite
- `cp -v` : show what is being copied

### Examples

```bash
cp samples.txt backup_samples.txt
cp -r raw_data backup_raw_data
cp -iv config.txt config_backup.txt
```

### Why it matters

Helpful when making backups before modifying files.

## 7. `mv`

Moves or renames files and directories.

### Syntax

```bash
mv source destination
```

### Important flags

- `mv -i` : ask before overwrite
- `mv -v` : show action performed

### Examples

```bash
mv test.txt final_notes.txt
mv results old_results
```

## 8. `rm`

Removes files or directories.

### Syntax

```bash
rm filename
```

### Important flags

- `rm -r` : remove directories recursively
- `rm -f` : force removal without prompt
- `rm -i` : ask before delete

### Examples

```bash
rm temp.txt
rm -r old_folder
rm -ri draft_results
```

### Warning

`rm` permanently deletes files. There is no recycle bin in standard Linux shells.

## 9. `find`

Searches for files and directories by name or type.

### Syntax

```bash
find path condition
```

### Common examples

```bash
find . -name "*.fastq"
find . -name "*.gz"
find . -type d
find /data -name "sample1*"
```

### Important flags and patterns

- `-name` : search by file name
- `-type f` : only files
- `-type d` : only directories

### Why it matters

Very useful when locating sequencing files in large project folders.
