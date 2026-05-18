---
title: Compression and File Transfer
parent: Linux Basics
nav_order: 7
---

# Compression and File Transfer

Genomics files are often very large, so students should know the basics of compression and transfer.

## 1. `tar`

Creates or extracts archive files.

### Syntax

```bash
tar [options] archive_name files
```

### Important flags

- `-c` : create archive
- `-x` : extract archive
- `-v` : verbose output
- `-f` : archive file name
- `-z` : use gzip compression

### Examples

```bash
tar -cvf project.tar project/
tar -xvf project.tar
tar -czvf reads.tar.gz reads/
tar -xzvf reads.tar.gz
```

## 2. `gzip`

Compresses files.

### Syntax

```bash
gzip filename
```

### Important flags

- `gzip -d` : decompress
- `gzip -k` : keep original file

### Examples

```bash
gzip reads.fastq
gzip -d reads.fastq.gz
```

### Why it matters

FASTQ files are commonly stored as `.fastq.gz`.

## 3. `gunzip`

Decompresses gzip files.

### Syntax

```bash
gunzip filename.gz
```

### Example

```bash
gunzip sample.fastq.gz
```

## 4. `zip` and `unzip`

Compresses and extracts `.zip` archives.

### Syntax

```bash
zip archive.zip file1 file2
unzip archive.zip
```

### Examples

```bash
zip results.zip results.txt summary.txt
unzip results.zip
```

## 5. `scp`

Copies files between local and remote machines securely.

### Syntax

```bash
scp source destination
```

### Important flags

- `scp -r` : copy directories recursively

### Examples

```bash
scp sample.fastq.gz user@server:/data/project/
scp -r results/ user@server:/data/project/
scp user@server:/data/project/report.txt .
```

### Why it matters

Commonly used to move data between a laptop and a server.

## 6. `wget`

Downloads files from the web.

### Syntax

```bash
wget URL
```

### Important flags

- `wget -O output_name` : save with a custom name
- `wget -c` : continue interrupted download

### Examples

```bash
wget https://example.com/file.txt
wget -O genome.fa.gz https://example.com/genome.fa.gz
```

### Why it matters

Useful for downloading reference genomes, annotations, and example datasets.
