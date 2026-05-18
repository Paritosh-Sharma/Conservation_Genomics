---
title: Practice Solutions
parent: Linux Basics
nav_order: 9
---

# Practice Solutions

These are sample answers for the Linux practice tasks.

## Task 1

```bash
pwd
```

## Task 2

```bash
ls -la
```

## Task 3

```bash
cd raw_data
```

## Task 4

```bash
cd -
```

## Task 5

```bash
mkdir analysis
```

## Task 6

```bash
mkdir -p project/results/final
```

`-p` creates parent directories if they do not already exist.

## Task 7

```bash
touch notes.txt run.sh
```

## Task 8

```bash
cp samples.txt samples_backup.txt
```

## Task 9

```bash
mv notes.txt class_notes.txt
```

`mv` is used for both moving and renaming.

## Task 10

```bash
rm -ri old_results
```

## Task 11

```bash
find . -name "*.fastq"
```

## Task 12

```bash
cat samples.txt
```

## Task 13

```bash
less metadata.tsv
```

## Task 14

```bash
head -n 10 metadata.tsv
```

## Task 15

```bash
tail -n 20 pipeline.log
```

## Task 16

```bash
wc -l samples.txt
```

## Task 17

```bash
grep "BRCA1" genes.txt
```

## Task 18

```bash
grep -v "^#" annotation.gtf
```

`-v` means show lines that do not match the pattern.

## Task 19

```bash
cut -f 1 metadata.tsv
```

This assumes the file is tab-separated.

## Task 20

```bash
sort sample_ids.txt
```

## Task 21

```bash
sort sample_ids.txt | uniq -c
```

Sorting first makes duplicate lines adjacent, which is needed for `uniq`.

## Task 22

```bash
awk '{print $1, $3}' regions.bed
```

## Task 23

```bash
sed 's/sample/control/' design.txt
```

This shows the changed output on screen. It does not permanently edit the file.

## Task 24

```bash
chmod +x run.sh
```

## Task 25

```bash
ps -u "$USER"
```

## Task 26

```bash
kill 12345
```

If needed:

```bash
kill -9 12345
```

## Task 27

```bash
gzip report.txt
```

## Task 28

```bash
gunzip report.txt.gz
```

Another valid form is:

```bash
gzip -d report.txt.gz
```

## Task 29

```bash
tar -czvf project_backup.tar.gz project/
```

## Task 30

```bash
scp report.txt student@server.example.com:/home/student/backups/
```

## Task 31

```bash
wget -O notes.txt https://example.com/notes.txt
```

Replace the example URL with a real one.

## Task 32

```bash
ls *.txt
```

Here `*` matches any filename prefix before `.fastq.gz`.
