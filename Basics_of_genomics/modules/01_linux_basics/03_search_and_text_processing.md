# Searching and Text Processing

Searching and filtering text is one of the most important Linux skills in genomics.

## 1. `grep`

Searches for a pattern in a file.

### Syntax

```bash
grep pattern filename
```

### Important flags

- `grep -i` : ignore case
- `grep -n` : show line numbers
- `grep -v` : show lines that do not match
- `grep -r` : search recursively in directories
- `grep -w` : match whole words

### Examples

```bash
grep "BRCA1" genes.txt
grep -i "tumor" metadata.tsv
grep -v "^#" file.gtf
grep -n "ERROR" pipeline.log
```

### Why it matters

Useful for finding genes, errors, headers, and sample names.

## 2. `cut`

Extracts selected columns from a file.

### Syntax

```bash
cut -d "delimiter" -f field_number filename
```

### Important flags

- `-d` : delimiter
- `-f` : field number

### Examples

```bash
cut -f 1 genes.tsv
cut -d "," -f 2 metadata.csv
```

### Why it matters

Many genomics files are tab-separated, and `cut` helps inspect specific columns quickly.

## 3. `sort`

Sorts lines in a file.

### Syntax

```bash
sort filename
```

### Important flags

- `sort -n` : numeric sort
- `sort -r` : reverse order
- `sort -k 1` : sort by column 1

### Examples

```bash
sort genes.txt
sort -n counts.txt
sort -k 1 metadata.tsv
```

## 4. `uniq`

Removes repeated adjacent lines.

### Syntax

```bash
uniq filename
```

### Important flags

- `uniq -c` : count occurrences
- `uniq -d` : show duplicates only

### Examples

```bash
sort sample_ids.txt | uniq
sort sample_ids.txt | uniq -c
```

### Why it matters

Helpful for checking duplicate sample IDs.

## 5. `awk`

A powerful tool for selecting and printing columns.

### Syntax

```bash
awk '{print $1}' filename
```

### Examples

```bash
awk '{print $1}' genes.tsv
awk '{print $1, $3}' regions.bed
awk '$3 > 100' counts.tsv
```

### Why it matters

Very useful for working with BED, TSV, and count tables.

## 6. `sed`

Stream editor used to replace or modify text.

### Syntax

```bash
sed 's/old/new/' filename
```

### Important flags

- `sed 's/old/new/g'` : replace all matches in each line
- `sed -n '1,10p'` : print selected lines

### Examples

```bash
sed 's/sample/control/' design.txt
sed -n '1,5p' metadata.tsv
```

### Why it matters

Useful for quick cleanup of metadata and text files.
